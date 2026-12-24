import '../models/enums.dart';
import '../models/maintenance_record.dart';
import '../models/maintenance_system.dart';
import '../models/maintenance_type.dart';
import 'app_database.dart';

class MaintenanceDao {
  // ---- 主系統 ----
  Future<List<MaintenanceSystem>> systems(VehicleType t) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('maintenance_systems',
        where: 'vehicle_type = ?',
        whereArgs: [t.name],
        orderBy: 'sort_order ASC, id ASC');
    return rows.map(MaintenanceSystem.fromMap).toList();
  }

  Future<int> insertSystem(MaintenanceSystem s) async {
    final db = await AppDatabase.instance.db;
    final max = (await db.rawQuery(
            'SELECT COALESCE(MAX(sort_order), -1) m FROM maintenance_systems WHERE vehicle_type = ?',
            [s.vehicleType.name]))
        .first['m'] as int;
    return db.insert(
        'maintenance_systems',
        MaintenanceSystem(
                name: s.name, vehicleType: s.vehicleType, sortOrder: max + 1)
            .toMap());
  }

  Future<void> updateSystem(MaintenanceSystem s) async {
    final db = await AppDatabase.instance.db;
    await db.update('maintenance_systems', s.toMap(),
        where: 'id = ?', whereArgs: [s.id]);
  }

  /// 刪除主系統時，其下所有零件與保養紀錄一併刪除。
  Future<void> deleteSystem(int id) async {
    final db = await AppDatabase.instance.db;
    await db.transaction((txn) async {
      await txn.delete('maintenance_types',
          where: 'system_id = ?', whereArgs: [id]);
      await txn.delete('maintenance_systems', where: 'id = ?', whereArgs: [id]);
    });
  }

  // ---- 零件 ----
  Future<List<MaintenanceType>> parts(VehicleType t) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('maintenance_types',
        where: 'vehicle_type = ?',
        whereArgs: [t.name],
        orderBy: 'sort_order ASC, id ASC');
    return rows.map(MaintenanceType.fromMap).toList();
  }

  Future<int> insertPart(MaintenanceType p) async {
    final db = await AppDatabase.instance.db;
    final max = (await db.rawQuery(
            'SELECT COALESCE(MAX(sort_order), -1) m FROM maintenance_types WHERE vehicle_type = ?',
            [p.vehicleType.name]))
        .first['m'] as int;
    final map = p.toMap()..['sort_order'] = max + 1;
    return db.insert('maintenance_types', map);
  }

  Future<void> updatePart(MaintenanceType p) async {
    final db = await AppDatabase.instance.db;
    await db.update('maintenance_types', p.toMap(),
        where: 'id = ?', whereArgs: [p.id]);
  }

  /// 刪除零件時，該零件的保養紀錄會一併刪除。
  Future<void> deletePart(int id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('maintenance_types', where: 'id = ?', whereArgs: [id]);
  }

  // ---- 保養紀錄 ----
  /// 依里程、日期由大到小排序。
  Future<List<MaintenanceRecord>> recordsForVehicle(int vehicleId) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query(
      'maintenance_records',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'odometer DESC, date DESC, id DESC',
    );
    return rows.map(MaintenanceRecord.fromMap).toList();
  }

  Future<int> insertRecord(MaintenanceRecord r) async {
    final db = await AppDatabase.instance.db;
    return db.insert('maintenance_records', r.toMap());
  }

  Future<void> updateRecord(MaintenanceRecord r) async {
    final db = await AppDatabase.instance.db;
    await db.update('maintenance_records', r.toMap(),
        where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> deleteRecord(int id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('maintenance_records', where: 'id = ?', whereArgs: [id]);
  }
}
