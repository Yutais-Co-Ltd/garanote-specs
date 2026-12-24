import '../database/fuel_dao.dart';
import '../database/maintenance_dao.dart';
import '../database/vehicle_dao.dart';
import '../models/fuel_record.dart';
import '../models/maintenance_record.dart';
import '../models/maintenance_system.dart';
import '../models/maintenance_type.dart';
import '../models/vehicle.dart';
import 'app_state.dart';

/// 所有寫入操作的入口：負責里程同步並通知畫面更新。
class RecordService {
  static final _vehicles = VehicleDao();
  static final _fuel = FuelDao();
  static final _maint = MaintenanceDao();

  /// 若紀錄里程大於車輛目前總里程，同步更新車輛里程。
  static Future<void> _syncOdometer(int vehicleId, int odometer) async {
    final v = await _vehicles.byId(vehicleId);
    if (v != null && odometer > v.odometer) {
      await _vehicles.updateOdometer(vehicleId, odometer);
    }
  }

  // ---- 車輛 ----
  static Future<void> saveVehicle(Vehicle v) async {
    if (v.id == null) {
      final id = await _vehicles.insert(v);
      appState.currentVehicleId ??= id;
    } else {
      await _vehicles.update(v);
    }
    await appState.load();
  }

  static Future<void> setDefaultVehicle(int id) async {
    await _vehicles.setDefault(id);
    await appState.load();
  }

  static Future<void> deleteVehicle(int id) async {
    await _vehicles.delete(id);
    await appState.load();
  }

  // ---- 加油 ----
  static Future<void> saveFuel(FuelRecord r) async {
    if (r.id == null) {
      await _fuel.insert(r);
    } else {
      await _fuel.update(r);
    }
    await _syncOdometer(r.vehicleId, r.odometer);
    await appState.load();
  }

  static Future<void> deleteFuel(int id) async {
    await _fuel.delete(id);
    await appState.load();
  }

  // ---- 保養紀錄 ----
  static Future<void> saveMaintenance(MaintenanceRecord r) async {
    if (r.id == null) {
      await _maint.insertRecord(r);
    } else {
      await _maint.updateRecord(r);
    }
    await _syncOdometer(r.vehicleId, r.odometer);
    await appState.load();
  }

  static Future<void> deleteMaintenance(int id) async {
    await _maint.deleteRecord(id);
    await appState.load();
  }

  // ---- 主系統 ----
  static Future<void> saveSystem(MaintenanceSystem s) async {
    if (s.id == null) {
      await _maint.insertSystem(s);
    } else {
      await _maint.updateSystem(s);
    }
    await appState.load();
  }

  static Future<void> deleteSystem(int id) async {
    await _maint.deleteSystem(id);
    await appState.load();
  }

  // ---- 零件 ----
  static Future<void> savePart(MaintenanceType t) async {
    if (t.id == null) {
      await _maint.insertPart(t);
    } else {
      await _maint.updatePart(t);
    }
    await appState.load();
  }

  static Future<void> deletePart(int id) async {
    await _maint.deletePart(id);
    await appState.load();
  }
}
