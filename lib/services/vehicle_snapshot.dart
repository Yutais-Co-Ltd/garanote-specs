import '../database/fuel_dao.dart';
import '../database/maintenance_dao.dart';
import '../models/fuel_record.dart';
import '../models/maintenance_record.dart';
import '../models/maintenance_system.dart';
import '../models/maintenance_type.dart';
import '../models/vehicle.dart';
import 'fuel_calculator.dart';
import 'maintenance_calculator.dart';

/// 單一車輛在畫面上所需的全部資料。
class VehicleSnapshot {
  final Vehicle vehicle;
  final List<FuelRecord> fuelRecords; // 里程由小到大
  final FuelAnalysis analysis;
  final List<MaintenanceSystem> systems;
  final List<MaintenanceType> types; // 該車種所有零件
  final List<MaintenanceRecord> maintenanceRecords; // 里程由大到小
  final List<MaintenanceStatus> statuses;

  const VehicleSnapshot({
    required this.vehicle,
    required this.fuelRecords,
    required this.analysis,
    required this.systems,
    required this.types,
    required this.maintenanceRecords,
    required this.statuses,
  });

  /// 首頁需顯示的零件：黃燈／紅燈，以及使用者釘選者。
  List<MaintenanceStatus> get overviewStatuses {
    final list =
        statuses.where((s) => s.needsAttention || s.type.pinned).toList();
    int rank(MaintenanceStatus s) => switch (s.level) {
          MaintenanceLevel.red => 0,
          MaintenanceLevel.yellow => 1,
          _ => 2,
        };
    list.sort((a, b) => rank(a).compareTo(rank(b)));
    return list;
  }

  static Future<VehicleSnapshot> load(Vehicle v) async {
    final fuel = await FuelDao().forVehicle(v.id!);
    final maint = MaintenanceDao();
    final systems = await maint.systems(v.type);
    final types = await maint.parts(v.type);
    final records = await maint.recordsForVehicle(v.id!);
    return VehicleSnapshot(
      vehicle: v,
      fuelRecords: fuel,
      analysis: FuelCalculator.analyze(fuel),
      systems: systems,
      types: types,
      maintenanceRecords: records,
      statuses: MaintenanceCalculator.build(
        types: types,
        records: records,
        currentOdometer: v.odometer,
      ),
    );
  }
}
