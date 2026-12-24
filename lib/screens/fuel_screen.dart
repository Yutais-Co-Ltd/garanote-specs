import 'package:material_ui/material_ui.dart';

import '../models/converters.dart';
import '../services/app_state.dart';
import '../services/fuel_price_service.dart';
import '../services/vehicle_snapshot.dart';
import '../widgets/common_widgets.dart';
import '../widgets/vehicle_widgets.dart';
import 'fuel_form_screen.dart';

class FuelScreen extends StatefulWidget {
  const FuelScreen({super.key});

  @override
  State<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends State<FuelScreen> {
  late Future<VehicleSnapshot?> _future = _make();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('加油'), actions: vehicleActions(context)),
      body: FutureBuilder<VehicleSnapshot?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done && !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data;
          if (s == null) return const EmptyVehiclePrompt();
          final a = s.analysis;
          final list = s.fuelRecords.reversed.toList();
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              heroTag: 'fab_fuel',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => FuelFormScreen(vehicle: s.vehicle)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('新增加油'),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              children: [
                Row(children: [
                  Expanded(
                    child: StatCard(
                      title: '累計油耗',
                      value: a.cumulative?.text ?? '—',
                      subtitle: a.cumulative?.costText,
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      title: '最近一次油耗',
                      value: a.latest?.text ?? '—',
                      subtitle: a.latest?.costText,
                    ),
                  ),
                ]),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            FuelPriceService.openNearbyGasStations(brand: '中油'),
                        icon: const Icon(Icons.near_me, size: 18),
                        label: const Text('附近中油加油站'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            FuelPriceService.openNearbyGasStations(brand: '台塑'),
                        icon: const Icon(Icons.near_me, size: 18),
                        label: const Text('附近台塑加油站'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('尚無加油紀錄，點右下角新增')),
                  ),
                for (final r in list)
                  Card(
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              FuelFormScreen(vehicle: s.vehicle, record: r),
                        ),
                      ),
                      leading: CircleAvatar(
                        child: Text(r.fuelType.label,
                            style: const TextStyle(fontSize: 12)),
                      ),
                      title: Text('${formatDate(r.date)}・${r.odometer} km'),
                      subtitle: Text(
                        '${r.quantity.toStringAsFixed(2)} ${r.fuelType.quantityUnit}'
                        '・單價 ${r.unitPrice.toStringAsFixed(2)}'
                        '${r.isFull ? '' : '・未加滿'}\n'
                        '單次油耗：${a.perRecord[r.id]?.text ?? (r.isFull ? '—' : '併入下次計算')}',
                      ),
                      isThreeLine: true,
                      trailing: Text('${r.totalAmount.round()} 元',
                          style: Theme.of(context).textTheme.titleSmall),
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