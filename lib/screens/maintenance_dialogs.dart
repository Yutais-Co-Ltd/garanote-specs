import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../models/maintenance_system.dart';
import '../models/maintenance_type.dart';
import '../services/record_service.dart';
import '../widgets/interval_fields.dart';

/// 新增／編輯主系統。
Future<void> showSystemDialog(
  BuildContext context,
  VehicleType type, {
  MaintenanceSystem? system,
}) async {
  final ctrl = TextEditingController(text: system?.name ?? '');
  final formKey = GlobalKey<FormState>();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(system == null ? '新增主系統' : '編輯主系統'),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: '系統名稱'),
          validator: (v) => (v == null || v.trim().isEmpty) ? '請輸入名稱' : null,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消')),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
          },
          child: const Text('儲存'),
        ),
      ],
    ),
  );
  if (ok == true) {
    await RecordService.saveSystem(MaintenanceSystem(
      id: system?.id,
      name: ctrl.text.trim(),
      vehicleType: type,
      sortOrder: system?.sortOrder ?? 0,
    ));
  }
}

/// 新增／編輯零件（含追蹤模式、預設間隔與釘選）。
Future<void> showPartDialog(
  BuildContext context, {
  required VehicleType vehicleType,
  required List<MaintenanceSystem> systems,
  int? systemId,
  MaintenanceType? part,
}) async {
  if (systems.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('請先新增主系統')));
    return;
  }
  final name = TextEditingController(text: part?.name ?? '');
  final isNew = part == null;
  final oldKm = part?.defaultIntervalKm ?? 0;
  final km = TextEditingController(
      text: isNew ? '5000' : (oldKm > 0 ? '$oldKm' : ''));
  final formKey = GlobalKey<FormState>();
  var sysId = part?.systemId ?? systemId ?? systems.first.id;
  if (!systems.any((s) => s.id == sysId)) sysId = systems.first.id;
  var mode = part?.trackMode ?? TrackMode.cycle;
  var kmOn = isNew || oldKm > 0;
  var monthsOn = part?.defaultIntervalMonths != null;
  var months = part?.defaultIntervalMonths ?? 12;
  var pinned = part?.pinned ?? false;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(isNew ? '新增零件' : '編輯零件'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: '零件名稱'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? '請輸入名稱' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: sysId,
                  decoration: const InputDecoration(labelText: '所屬主系統'),
                  items: [
                    for (final s in systems)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (v) => sysId = v ?? sysId,
                ),
                const SizedBox(height: 12),
                SegmentedButton<TrackMode>(
                  segments: [
                    for (final m in TrackMode.values)
                      ButtonSegment(
                          value: m,
                          label: Text(m.label,
                              style: const TextStyle(fontSize: 12))),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => setS(() => mode = s.first),
                ),
                const SizedBox(height: 8),
                if (mode == TrackMode.cycle) ...[
                  const Text('預設間隔（新增保養紀錄時自動帶入，先到為準）',
                      style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  KmIntervalField(
                    enabled: kmOn,
                    onToggle: (v) => setS(() => kmOn = v),
                    controller: km,
                    label: '預設間隔里程 (km)',
                  ),
                  const SizedBox(height: 8),
                  MonthsIntervalField(
                    enabled: monthsOn,
                    months: months,
                    onToggle: (v) => setS(() => monthsOn = v),
                    onChanged: (m) => months = m,
                  ),
                ] else
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('不設定到期上限，只記錄更換日期與里程，並計算已服役里程與前一次壽命。',
                        style: TextStyle(fontSize: 12)),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('釘選至首頁總覽'),
                  value: pinned,
                  onChanged: (v) => setS(() => pinned = v),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('儲存'),
          ),
        ],
      ),
    ),
  );
  if (ok == true) {
    final cyc = mode == TrackMode.cycle;
    await RecordService.savePart(MaintenanceType(
      id: part?.id,
      name: name.text.trim(),
      defaultIntervalKm: cyc && kmOn ? (int.tryParse(km.text.trim()) ?? 0) : 0,
      defaultIntervalMonths: cyc && monthsOn ? months : null,
      sortOrder: part?.sortOrder ?? 0,
      systemId: sysId,
      vehicleType: vehicleType,
      trackMode: mode,
      pinned: pinned,
    ));
  }
}
