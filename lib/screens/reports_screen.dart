import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../services/app_state.dart';
import '../services/vehicle_snapshot.dart';
import '../widgets/common_widgets.dart';
import '../widgets/vehicle_widgets.dart';

enum _ReportRange {
  m6('近 6 個月', 6),
  m12('近 12 個月', 12),
  all('全部', 0);

  const _ReportRange(this.label, this.months);
  final String label;
  final int months;
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late Future<VehicleSnapshot?> _future = _make();
  _ReportRange _range = _ReportRange.m6;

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

  static String _ym(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('統計報表'), actions: vehicleActions(context)),
      body: FutureBuilder<VehicleSnapshot?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done && !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data;
          if (s == null) return const EmptyVehiclePrompt();

          final now = DateTime.now();
          final DateTime? cutoff = _range.months == 0
              ? null
              : DateTime(now.year, now.month - (_range.months - 1), 1);

          final fuels = s.fuelRecords
              .where((r) => cutoff == null || !r.date.isBefore(cutoff))
              .toList();
          final maints = s.maintenanceRecords
              .where((r) => cutoff == null || !r.date.isBefore(cutoff))
              .toList();

          final double fuelTotal =
              fuels.fold(0.0, (sum, r) => sum + r.totalAmount);
          final double maintTotal =
              maints.fold(0.0, (sum, r) => sum + r.cost);
          final double grandTotal = fuelTotal + maintTotal;

          // 計算區間行駛里程與每公里平均成本
          final allOdometers = <int>[
            ...fuels.map((e) => e.odometer),
            ...maints.map((e) => e.odometer),
          ]..sort();
          String costPerKmText = '—';
          if (allOdometers.length >= 2) {
            final dist = allOdometers.last - allOdometers.first;
            if (dist > 0 && grandTotal > 0) {
              costPerKmText = '${(grandTotal / dist).toStringAsFixed(2)} 元/km';
            }
          }

          // 建立月份序列（近 6/12 個月補齊空月份；全部則依紀錄起訖月份展開）
          final List<DateTime> monthSlots = [];
          if (_range.months > 0) {
            for (int i = _range.months - 1; i >= 0; i--) {
              monthSlots.add(DateTime(now.year, now.month - i, 1));
            }
          } else {
            final dates = [
              ...fuels.map((e) => e.date),
              ...maints.map((e) => e.date),
            ]..sort();
            if (dates.isNotEmpty) {
              var cur = DateTime(dates.first.year, dates.first.month, 1);
              final end = DateTime(dates.last.year, dates.last.month, 1);
              while (!cur.isAfter(end)) {
                monthSlots.add(cur);
                cur = DateTime(cur.year, cur.month + 1, 1);
              }
            }
          }

          final fuelByYm = <String, double>{};
          for (final r in fuels) {
            final k = _ym(r.date);
            fuelByYm[k] = (fuelByYm[k] ?? 0) + r.totalAmount;
          }
          final maintByYm = <String, double>{};
          for (final r in maints) {
            final k = _ym(r.date);
            maintByYm[k] = (maintByYm[k] ?? 0) + r.cost;
          }

          // 依保養主系統彙總金額
          final typeToSystemId = <int, int?>{
            for (final t in s.types)
              if (t.id != null) t.id!: t.systemId,
          };
          final systemNameMap = <int, String>{
            for (final sys in s.systems)
              if (sys.id != null) sys.id!: sys.name,
          };
          final maintBySystem = <String, double>{};
          for (final r in maints) {
            if (r.cost <= 0) continue;
            final sysId = typeToSystemId[r.maintenanceTypeId];
            final sysName =
                sysId != null ? (systemNameMap[sysId] ?? '其他保養') : '其他保養';
            maintBySystem[sysName] = (maintBySystem[sysName] ?? 0) + r.cost;
          }
          final sortedSystems = maintBySystem.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
            children: [
              SegmentedButton<_ReportRange>(
                segments: [
                  for (final r in _ReportRange.values)
                    ButtonSegment(value: r, label: Text(r.label)),
                ],
                selected: {_range},
                onSelectionChanged: (sel) =>
                    setState(() => _range = sel.first),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: '區間總支出',
                      value: '${grandTotal.round()} 元',
                      subtitle: '平均成本 $costPerKmText',
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      title: '加油／保養比',
                      value: grandTotal > 0
                          ? '${(fuelTotal / grandTotal * 100).round()}% / ${(maintTotal / grandTotal * 100).round()}%'
                          : '—',
                      subtitle:
                          '油 ${fuelTotal.round()}・保 ${maintTotal.round()}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTrendCard(context, monthSlots, fuelByYm, maintByYm),
              const SizedBox(height: 8),
              _buildPieCard(context, sortedSystems, maintTotal),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTrendCard(
    BuildContext context,
    List<DateTime> slots,
    Map<String, double> fuelByYm,
    Map<String, double> maintByYm,
  ) {
    final fuelSpots = <FlSpot>[];
    final maintSpots = <FlSpot>[];
    double maxY = 0;

    for (int i = 0; i < slots.length; i++) {
      final k = _ym(slots[i]);
      final f = fuelByYm[k] ?? 0;
      final m = maintByYm[k] ?? 0;
      fuelSpots.add(FlSpot(i.toDouble(), f));
      maintSpots.add(FlSpot(i.toDouble(), m));
      if (f > maxY) maxY = f;
      if (m > maxY) maxY = m;
    }

    final hasData = slots.isNotEmpty && maxY > 0;
    final step = slots.length > 8 ? 2 : 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('每月支出趨勢',
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                _legendDot(Colors.orange, '油資'),
                const SizedBox(width: 10),
                _legendDot(Colors.blue, '保養'),
              ],
            ),
            const SizedBox(height: 16),
            if (!hasData)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('此區間尚無支出紀錄，新增加油或保養後將自動繪製折線圖',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              )
            else
              SizedBox(
                height: 210,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY * 1.2,
                    gridData: const FlGridData(show: true, drawVerticalLine: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          getTitlesWidget: (v, meta) {
                            if (v == meta.max) return const SizedBox.shrink();
                            return Text(
                              v >= 1000
                                  ? '${(v / 1000).toStringAsFixed(1)}k'
                                  : v.round().toString(),
                              style: const TextStyle(fontSize: 10),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          interval: 1,
                          getTitlesWidget: (v, meta) {
                            final idx = v.round();
                            if (idx < 0 ||
                                idx >= slots.length ||
                                idx % step != 0) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text('${slots[idx].month}月',
                                  style: const TextStyle(fontSize: 10)),
                            );
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: fuelSpots,
                        isCurved: true,
                        preventCurveOverShooting: true,
                        color: Colors.orange,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.orange.withValues(alpha: 0.12),
                        ),
                      ),
                      LineChartBarData(
                        spots: maintSpots,
                        isCurved: true,
                        preventCurveOverShooting: true,
                        color: Colors.blue,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.blue.withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieCard(
    BuildContext context,
    List<MapEntry<String, double>> entries,
    double maintTotal,
  ) {
    const palette = <Color>[
      Colors.blue,
      Colors.teal,
      Colors.amber,
      Colors.deepOrange,
      Colors.indigo,
      Colors.purple,
      Colors.green,
      Colors.brown,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('保養類別支出佔比', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (entries.isEmpty || maintTotal <= 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text('此區間尚無帶金額的保養紀錄',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              )
            else ...[
              SizedBox(
                height: 190,
                child: PieChart(
                  PieChartData(
                    centerSpaceRadius: 34,
                    sectionsSpace: 2,
                    sections: [
                      for (int i = 0; i < entries.length; i++)
                        PieChartSectionData(
                          value: entries[i].value,
                          color: palette[i % palette.length],
                          radius: 52,
                          title:
                              '${(entries[i].value / maintTotal * 100).round()}%',
                          titleStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < entries.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: palette[i % palette.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(entries[i].key,
                            style: const TextStyle(fontSize: 13)),
                      ),
                      Text(
                        '${entries[i].value.round()} 元 (${(entries[i].value / maintTotal * 100).toStringAsFixed(1)}%)',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}