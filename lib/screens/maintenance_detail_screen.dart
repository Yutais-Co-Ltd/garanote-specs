import 'package:material_ui/material_ui.dart';

import '../models/converters.dart';
import '../models/enums.dart';
import '../models/maintenance_record.dart';
import '../models/maintenance_type.dart';
import '../services/app_state.dart';
import '../services/maintenance_calculator.dart';
import '../services/record_service.dart';
import '../services/vehicle_snapshot.dart';
import '../widgets/common_widgets.dart';
import '../widgets/vehicle_widgets.dart';
import 'maintenance_dialogs.dart';
import 'maintenance_form_screen.dart';

/// 單一零件的最新狀態與完整歷史紀錄。
class MaintenanceDetailScreen extends StatefulWidget {
  final int typeId;
  const MaintenanceDetailScreen({super.key, required this.typeId});

  @override
  State<MaintenanceDetailScreen> createState() =>
      _MaintenanceDetailScreenState();
}

class _MaintenanceDetailScreenState extends State<MaintenanceDetailScreen> {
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

  void _openForm(VehicleSnapshot s, MaintenanceType type,
      [MaintenanceRecord? record]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaintenanceFormScreen(
          vehicle: s.vehicle,
          types: s.types,
          systems: s.systems,
          presetType: type,
          record: record,
        ),
      ),
    );
  }

  Future<void> _deletePart(MaintenanceType type) async {
    final nav = Navigator.of(context);
    final ok = await confirmDialog(
      context,
      title: '刪除零件',
      message: '確定要刪除「${type.name}」嗎？所有車輛該零件的保養紀錄也會一併刪除。',
    );
    if (!ok) return;
    await RecordService.deletePart(type.id!);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VehicleSnapshot?>(
      future: _future,
      builder: (context, snap) {
        final s = snap.data;
        if (s == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final matches = s.types.where((t) => t.id == widget.typeId);
        if (matches.isEmpty) {
          return Scaffold(
              appBar: AppBar(), body: const Center(child: Text('此零件已不存在')));
        }
        final type = matches.first;
        final status = s.statuses.firstWhere((e) => e.type.id == type.id);
        final history = s.maintenanceRecords
            .where((r) => r.maintenanceTypeId == type.id)
            .toList();
        return Scaffold(
          appBar: AppBar(
            title: Text('${type.name}・歷史紀錄'),
            actions: [
              IconButton(
                tooltip: '編輯零件',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => showPartDialog(
                  context,
                  vehicleType: s.vehicle.type,
                  systems: s.systems,
                  part: type,
                ),
              ),
              IconButton(
                tooltip: '刪除零件',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deletePart(type),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_maintenance_detail',
            onPressed: () => _openForm(s, type),
            icon: const Icon(Icons.add),
            label: const Text('新增保養'),
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(type.trackMode.label,
                        style: Theme.of(context).textTheme.labelMedium),
                    MaintenanceProgressTile(status: status),
                    if (status.latest != null &&
                        status.level != MaintenanceLevel.tracking)
                      Text('上次保養：${status.latest!.odometer} km'
                          '（${formatDate(status.latest!.date)}）'),
                    if (status.level == MaintenanceLevel.tracking)
                      Text('目前已服役 ${status.servedKm} km'
                          '${status.lifespanKm == null ? '' : '；前一次零件實際壽命 ${status.lifespanKm} km'}'),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (history.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('尚無保養紀錄')),
                ),
              for (final r in history)
                ListTile(
                  title: Text('${formatDate(r.date)}・${r.odometer} km'),
                  subtitle: Text([
                    if (r.brand.isNotEmpty || r.model.isNotEmpty)
                      '${r.brand} ${r.model}'.trim(),
                    '數量 ${_n(r.quantity)} × 單價 ${_n(r.unitPrice)} + 工資 ${_n(r.labor)}'
                        ' = 總計 ${_n(r.cost)} 元',
                    if (type.trackMode == TrackMode.cycle)
                      _reminder(r),
                    if (r.note.isNotEmpty) r.note,
                  ].join('\n')),
                  isThreeLine: true,
                  onTap: () => _openForm(s, type, r),
                ),
            ],
          ),
        );
      },
    );
  }

  String _n(double v) => v == v.roundToDouble()
      ? v.toStringAsFixed(0)
      : double.parse(v.toStringAsFixed(2)).toString();

  String _reminder(MaintenanceRecord r) {
    final parts = [
      if (r.nextIntervalKm != null) '${r.nextIntervalKm} km',
      if (r.nextIntervalMonths != null) _months(r.nextIntervalMonths!),
    ];
    return parts.isEmpty ? '不提醒' : '下次間隔 ${parts.join(' 或 ')}（先到為準）';
  }

  String _months(int m) => (m >= 24 && m % 12 == 0) ? '${m ~/ 12} 年' : '$m 個月';
}

/// 零件狀態卡（保養分頁展開後使用）。
class PartStatusTile extends StatelessWidget {
  final MaintenanceStatus status;
  final VoidCallback onTap;
  const PartStatusTile({super.key, required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = status.latest;
    final brand = l == null
        ? ''
        : [l.brand, l.model].where((e) => e.isNotEmpty).join(' ');
    return ListTile(
      onTap: onTap,
      dense: true,
      title: MaintenanceProgressTile(status: status),
      subtitle: l == null
          ? null
          : Text([
              if (brand.isNotEmpty) '耗材：$brand',
              '上次 ${l.odometer} km（${formatDate(l.date)}）',
              if (status.level != MaintenanceLevel.tracking &&
                  status.remainingKm != null)
                '下次建議 ${l.odometer + (l.nextIntervalKm ?? 0)} km',
            ].join('・')),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
