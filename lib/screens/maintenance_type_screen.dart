import 'package:material_ui/material_ui.dart';

import '../database/maintenance_dao.dart';
import '../models/enums.dart';
import '../models/maintenance_system.dart';
import '../models/maintenance_type.dart';
import '../services/app_state.dart';
import '../services/record_service.dart';
import '../widgets/vehicle_widgets.dart';
import 'maintenance_dialogs.dart';

/// 系統與零件管理：新增、編輯、刪除主系統與零件。
class MaintenanceTypeScreen extends StatefulWidget {
  const MaintenanceTypeScreen({super.key});

  @override
  State<MaintenanceTypeScreen> createState() => _MaintenanceTypeScreenState();
}

class _MaintenanceTypeScreenState extends State<MaintenanceTypeScreen> {
  late Future<(List<MaintenanceSystem>, List<MaintenanceType>)> _future =
      _load();

  VehicleType get _vehicleType =>
      appState.current?.type ?? VehicleType.motorcycle;

  Future<(List<MaintenanceSystem>, List<MaintenanceType>)> _load() async {
    final d = MaintenanceDao();
    return (await d.systems(_vehicleType), await d.parts(_vehicleType));
  }

  void _onChange() {
    final f = _load();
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

  Future<void> _deleteSystem(MaintenanceSystem s) async {
    final ok = await confirmDialog(context,
        title: '刪除主系統',
        message: '確定要刪除「${s.name}」嗎？其下所有零件與保養紀錄也會一併刪除。');
    if (ok) await RecordService.deleteSystem(s.id!);
  }

  Future<void> _deletePart(MaintenanceType t) async {
    final ok = await confirmDialog(context,
        title: '刪除零件',
        message: '確定要刪除「${t.name}」嗎？所有車輛該零件的保養紀錄也會一併刪除。');
    if (ok) await RecordService.deletePart(t.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('系統與零件管理（${_vehicleType.label}）')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_manage',
        onPressed: () => showSystemDialog(context, _vehicleType),
        icon: const Icon(Icons.add),
        label: const Text('新增主系統'),
      ),
      body: FutureBuilder<(List<MaintenanceSystem>, List<MaintenanceType>)>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (systems, parts) = snap.data!;
          if (systems.isEmpty) return const Center(child: Text('尚無主系統'));
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final sys in systems) ...[
                ListTile(
                  tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  title: Text(sys.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      tooltip: '新增零件',
                      icon: const Icon(Icons.add),
                      onPressed: () => showPartDialog(context,
                          vehicleType: _vehicleType,
                          systems: systems,
                          systemId: sys.id),
                    ),
                    IconButton(
                      tooltip: '編輯系統',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          showSystemDialog(context, _vehicleType, system: sys),
                    ),
                    IconButton(
                      tooltip: '刪除系統',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteSystem(sys),
                    ),
                  ]),
                ),
                for (final p in parts.where((e) => e.systemId == sys.id))
                  ListTile(
                    title: Text(p.name),
                    subtitle: Text([
                      p.trackMode.label,
                      if (p.trackMode == TrackMode.cycle &&
                          p.defaultIntervalKm > 0)
                        '${p.defaultIntervalKm} km',
                      if (p.trackMode == TrackMode.cycle &&
                          p.defaultIntervalMonths != null)
                        '${p.defaultIntervalMonths} 個月',
                      if (p.pinned) '已釘選首頁',
                    ].join('・')),
                    onTap: () => showPartDialog(context,
                        vehicleType: _vehicleType, systems: systems, part: p),
                    trailing: IconButton(
                      tooltip: '刪除',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deletePart(p),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
