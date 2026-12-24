import 'converters.dart';
import 'enums.dart';

/// 保養主系統（例如：引擎與潤滑、煞車系統）。
class MaintenanceSystem {
  final int? id;
  final String name;
  final VehicleType vehicleType;
  final int sortOrder;

  const MaintenanceSystem({
    this.id,
    required this.name,
    required this.vehicleType,
    this.sortOrder = 0,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'vehicle_type': vehicleType.name,
        'sort_order': sortOrder,
      };

  factory MaintenanceSystem.fromMap(Map<String, Object?> m) =>
      MaintenanceSystem(
        id: m['id'] as int?,
        name: (m['name'] as String?) ?? '',
        vehicleType: VehicleType.parse(m['vehicle_type'] as String?),
        sortOrder: toInt(m['sort_order']),
      );
}
