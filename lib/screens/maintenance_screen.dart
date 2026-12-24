import 'package:material_ui/material_ui.dart';

import '../models/maintenance_system.dart';
import '../services/app_state.dart';
import '../services/record_service.dart';
import '../services/vehicle_snapshot.dart';
import '../widgets/vehicle_widgets.dart';
import 'maintenance_detail_screen.dart';
import 'maintenance_dialogs.dart';
import 'maintenance_form_screen.dart';
import 'maintenance_type_screen.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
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

  Future<void> _deleteSystem(MaintenanceSystem sys) async {
    final ok = await confirmDialog(
      context,
      title: '刪除主系統',
      message: '確定要刪除「${sys.name}」嗎？其下所有零件與保養紀錄也會一併刪除。',
    );
    if (ok) await RecordService.deleteSystem(sys.id!);
  }

  Widget _systemCard(VehicleSnapshot s, MaintenanceSystem sys) {
    final parts = s.statuses.where((e) => e.type.systemId == sys.id).toList();
    final attention = parts.where((e) => e.needsAttention).length;
    return Card(
      child: ExpansionTile(
        key: PageStorageKey('sys-${sys.id}'),
        initiallyExpanded: attention > 0,
        leading: const Icon(Icons.folder_open),
        title: Text(sys.name),
        subtitle: Text('${parts.length} 項零件'
            '${attention > 0 ? '・$attention 項需注意' : ''}'),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            switch (v) {
              case 'add':
                showPartDialog(context,
                    vehicleType: s.vehicle.type,
                    systems: s.systems,
                    systemId: sys.id);
              case 'edit':
                showSystemDialog(context, s.vehicle.type, system: sys);
              case 'delete':
                _deleteSystem(sys);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'add', child: Text('新增零件')),
            PopupMenuItem(value: 'edit', child: Text('編輯系統')),
            PopupMenuItem(value: 'delete', child: Text('刪除系統')),
          ],
        ),
        children: [
          for (final st in parts)
            PartStatusTile(
              status: st,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MaintenanceDetailScreen(typeId: st.type.id!),
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('新增零件'),
              onPressed: () => showPartDialog(context,
                  vehicleType: s.vehicle.type,
                  systems: s.systems,
                  systemId: sys.id),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('保養'),
        actions: [
          IconButton(
            tooltip: '系統與零件管理',
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MaintenanceTypeScreen()),
            ),
          ),
          ...vehicleActions(context),
        ],
      ),
      body: FutureBuilder<VehicleSnapshot?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done && !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final s = snap.data;
          if (s == null) return const EmptyVehiclePrompt();
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              heroTag: 'fab_maintenance',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MaintenanceFormScreen(
                      vehicle: s.vehicle, types: s.types, systems: s.systems),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('新增保養'),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
              children: [
                for (final sys in s.systems) _systemCard(s, sys),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('新增主系統'),
                    onPressed: () => showSystemDialog(context, s.vehicle.type),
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
