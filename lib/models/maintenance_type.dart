import 'converters.dart';
import 'enums.dart';

/// 保養零件（資料表 maintenance_types）：隸屬某個主系統與車種。
class MaintenanceType {
  final int? id;
  final String name;
  final int defaultIntervalKm; // 0 表示無預設里程間隔
  final int? defaultIntervalMonths; // null 表示無預設時間間隔
  final int sortOrder;
  final int? systemId;
  final VehicleType vehicleType;
  final TrackMode trackMode;
  final bool pinned; // 釘選至首頁總覽

  const MaintenanceType({
    this.id,
    required this.name,
    this.defaultIntervalKm = 0,
    this.defaultIntervalMonths,
    this.sortOrder = 0,
    this.systemId,
    this.vehicleType = VehicleType.motorcycle,
    this.trackMode = TrackMode.cycle,
    this.pinned = false,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'default_interval_km': defaultIntervalKm,
        'default_interval_months': defaultIntervalMonths,
        'sort_order': sortOrder,
        'system_id': systemId,
        'vehicle_type': vehicleType.name,
        'track_mode': trackMode.name,
        'pinned': pinned ? 1 : 0,
      };

  factory MaintenanceType.fromMap(Map<String, Object?> m) => MaintenanceType(
        id: m['id'] as int?,
        name: (m['name'] as String?) ?? '',
        defaultIntervalKm: toInt(m['default_interval_km']),
        defaultIntervalMonths: m['default_interval_months'] as int?,
        sortOrder: toInt(m['sort_order']),
        systemId: m['system_id'] as int?,
        vehicleType: VehicleType.parse(m['vehicle_type'] as String?),
        trackMode: TrackMode.parse(m['track_mode'] as String?),
        pinned: toInt(m['pinned']) == 1,
      );
}
