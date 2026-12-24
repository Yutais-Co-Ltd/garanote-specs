import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../models/vehicle.dart';
import '../services/app_state.dart';
import '../services/record_service.dart';
import '../widgets/vehicle_widgets.dart';
import 'vehicle_form_screen.dart';

/// 車庫管理：新增、編輯、刪除多台汽車或機車。
class GarageScreen extends StatelessWidget {
  const GarageScreen({super.key});

  void _openForm(BuildContext context, [Vehicle? v]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: v)),
    );
  }

  Future<void> _delete(BuildContext context, Vehicle v) async {
    final ok = await confirmDialog(
      context,
      title: '刪除車輛',
      message: '確定要刪除「${v.name}」嗎？該車所有加油與保養紀錄也會一併刪除。',
    );
    if (ok) await RecordService.deleteVehicle(v.id!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('車庫管理')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_garage',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('新增車輛'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final vehicles = appState.vehicles;
          if (vehicles.isEmpty) return const EmptyVehiclePrompt();
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: vehicles.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final v = vehicles[i];
              return ListTile(
                leading: Icon(v.type == VehicleType.car
                    ? Icons.directions_car
                    : Icons.two_wheeler),
                title: Text(v.name),
                subtitle: Text(
                    '${v.subtitle}${v.plate.isEmpty ? '' : '・${v.plate}'}・${v.powerType.label}・${v.odometer} km'),
                onTap: () => _openForm(context, v),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: v.isDefault ? '預設愛車' : '設為預設愛車',
                      icon: Icon(v.isDefault ? Icons.star : Icons.star_border),
                      onPressed: v.isDefault
                          ? null
                          : () => RecordService.setDefaultVehicle(v.id!),
                    ),
                    IconButton(
                      tooltip: '刪除',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(context, v),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
