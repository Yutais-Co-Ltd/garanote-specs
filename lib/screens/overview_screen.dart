import 'package:material_ui/material_ui.dart';

import '../models/converters.dart';
import '../models/enums.dart';
import '../services/app_state.dart';
import '../services/fuel_price_service.dart';
import '../services/vehicle_snapshot.dart';
import '../widgets/common_widgets.dart';
import '../widgets/vehicle_widgets.dart';
import 'fuel_form_screen.dart';
import 'maintenance_detail_screen.dart';
import 'maintenance_form_screen.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  late Future<VehicleSnapshot?> _future = _make();
  late Future<FuelPriceBoard?> _priceFuture = FuelPriceService.fetchPrices();
  bool _showFpcc = false;

  Future<VehicleSnapshot?> _make() {
    final v = appState.current;
    return v == null ? Future.value(null) : VehicleSnapshot.load(v);
  }

  void _onChange() {
    final f = _make();
    setState(() {
      _future = f;
    });
  }

  void _refreshPrices() {
    setState(() {
      _priceFuture = FuelPriceService.fetchPrices(forceRefresh: true);
    });
  }

  @override
  void initState() {
    super.initState();
    appState.addListener(_onChange);
  }

  @override
  void dispose() {
    appState.removeListener(_onChange);
    super.dispose();
  }

  void _quickAdd(VehicleSnapshot s) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.local_gas_station),
              title: const Text('新增加油紀錄'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => FuelFormScreen(vehicle: s.vehicle)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.build),
              title: const Text('新增保養紀錄'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MaintenanceFormScreen(
                        vehicle: s.vehicle, types: s.types, systems: s.systems),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelPriceCard(BuildContext context, FuelType defaultFuel) {
    return FutureBuilder<FuelPriceBoard?>(
      future: _priceFuture,
      builder: (context, snap) {
        final board = snap.data;
        final loading = snap.connectionState == ConnectionState.waiting &&
            board == null;

        final items = board == null
            ? const <(String, double, FuelType)>[]
            : _showFpcc
                ? [
                    ('92 無鉛', board.fpcc92, FuelType.f92),
                    ('95+ 無鉛', board.fpcc95, FuelType.f95),
                    ('98 無鉛', board.fpcc98, FuelType.f98),
                    ('超級柴油', board.fpccDiesel, null),
                  ]
                : [
                    ('92 無鉛', board.cpc92, FuelType.f92),
                    ('95 無鉛', board.cpc95, FuelType.f95),
                    ('98 無鉛', board.cpc98, FuelType.f98),
                    ('超級柴油', board.cpcDiesel, null),
                  ];

        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_gas_station, size: 20),
                    const SizedBox(width: 6),
                    Text('今日參考油價',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      segments: const [
                        ButtonSegment(value: false, label: Text('中油')),
                        ButtonSegment(value: true, label: Text('台塑')),
                      ],
                      selected: {_showFpcc},
                      onSelectionChanged: (s) =>
                          setState(() => _showFpcc = s.first),
                    ),
                    IconButton(
                      tooltip: '重新抓取油價',
                      visualDensity: VisualDensity.compact,
                      onPressed: _refreshPrices,
                      icon: const Icon(Icons.refresh, size: 20),
                    ),
                  ],
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(child: LinearProgressIndicator()),
                  )
                else if (board == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('暫時無法取得線上油價，請確認網路連線。',
                              style: TextStyle(fontSize: 12)),
                        ),
                        TextButton(
                            onPressed: _refreshPrices, child: const Text('重試')),
                      ],
                    ),
                  )
                else ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final (label, price, type) in items)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 4),
                            decoration: BoxDecoration(
                              color: (type == defaultFuel || (type == null && defaultFuel.label.contains('柴油')))
                                  ? Theme.of(context)
                                      .colorScheme
                                      .primaryContainer
                                  : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                Text(label,
                                    style: const TextStyle(fontSize: 11)),
                                const SizedBox(height: 2),
                                Text(
                                  price > 0 ? price.toStringAsFixed(1) : '—',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          board.effectiveDate.isEmpty
                              ? '單位：元／公升'
                              : '生效日 ${board.effectiveDate}・元／公升',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ),
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () => FuelPriceService.openNearbyGasStations(
                          brand: _showFpcc ? '台塑' : '中油',
                        ),
                        icon: const Icon(Icons.near_me, size: 16),
                        label: Text(_showFpcc ? '導航台塑站' : '導航中油站',
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('總覽'), actions: vehicleActions(context)),
      body: FutureBuilder<VehicleSnapshot?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done && !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data;
          if (s == null) return const EmptyVehiclePrompt();
          final v = s.vehicle;
          final a = s.analysis;
          final specs = [v.specBody, v.specEngine, v.specTransmission, v.specDrive]
              .where((e) => e.isNotEmpty)
              .join('・');
          final alerts = s.overviewStatuses;
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              heroTag: 'fab_overview',
              onPressed: () => _quickAdd(s),
              icon: const Icon(Icons.add),
              label: const Text('快速新增'),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(
                      v.type == VehicleType.car
                          ? Icons.directions_car
                          : Icons.two_wheeler,
                      size: 36,
                    ),
                    title: Text(v.name,
                        style: Theme.of(context).textTheme.titleLarge),
                    subtitle: Text(
                      '${v.subtitle}${v.plate.isEmpty ? '' : '・${v.plate}'}\n'
                      '${v.type.label}・${v.powerType.label}・預設燃料 ${v.defaultFuel.label}'
                      '${specs.isEmpty ? '' : '\n$specs'}'
                      '${v.manufactureDate == null ? '' : '\n出廠 ${formatDate(v.manufactureDate!)}'}'
                      '${v.engineNumber.isEmpty ? '' : '\n引擎號碼 ${v.engineNumber}'}',
                    ),
                    isThreeLine: true,
                    trailing: v.isDefault
                        ? const Icon(Icons.star, color: Colors.amber)
                        : null,
                  ),
                ),
                _buildFuelPriceCard(context, v.defaultFuel),
                Row(children: [
                  Expanded(
                    child: StatCard(title: '目前總里程', value: '${v.odometer} km'),
                  ),
                  Expanded(
                    child: StatCard(
                      title: '累計平均油耗',
                      value: a.cumulative?.text ?? '—',
                      subtitle: a.cumulative?.costText,
                    ),
                  ),
                ]),
                StatCard(
                  title: '最近一次油耗',
                  value: a.latest?.text ?? '—',
                  subtitle: a.latest?.costText,
                ),
                const SizedBox(height: 8),
                Text('保養提醒與釘選項目',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                if (alerts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('目前沒有到期預警項目。可在保養分頁的零件設定中釘選常看的項目。'),
                  ),
                for (final st in alerts)
                  MaintenanceProgressTile(
                    status: st,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MaintenanceDetailScreen(typeId: st.type.id!),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
