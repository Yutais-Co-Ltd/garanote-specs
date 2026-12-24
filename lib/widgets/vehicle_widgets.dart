import 'package:material_ui/material_ui.dart';

import '../services/app_state.dart';
import '../screens/garage_screen.dart';
import '../screens/vehicle_form_screen.dart';

/// AppBar 右上角的車輛切換與車庫管理。
List<Widget> vehicleActions(BuildContext context) {
  return [
    ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        if (appState.vehicles.isEmpty) return const SizedBox.shrink();
        return PopupMenuButton<int>(
          tooltip: '切換車輛',
          icon: const Icon(Icons.swap_horiz),
          onSelected: appState.select,
          itemBuilder: (_) => [
            for (final v in appState.vehicles)
              PopupMenuItem(
                value: v.id,
                child: Row(
                  children: [
                    Icon(
                      v.id == appState.currentVehicleId
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text('${v.name}（${v.type.label}）'),
                  ],
                ),
              ),
          ],
        );
      },
    ),
    IconButton(
      tooltip: '車庫管理',
      icon: const Icon(Icons.garage_outlined),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const GarageScreen()),
      ),
    ),
  ];
}

/// 尚未建立車輛時的提示。
class EmptyVehiclePrompt extends StatelessWidget {
  const EmptyVehiclePrompt({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.two_wheeler, size: 64),
          const SizedBox(height: 12),
          const Text('尚未建立任何車輛'),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('新增愛車'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VehicleFormScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = '刪除',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmText)),
      ],
    ),
  );
  return ok ?? false;
}

Future<DateTime?> pickDate(BuildContext context, DateTime initial) =>
    showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1980),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
