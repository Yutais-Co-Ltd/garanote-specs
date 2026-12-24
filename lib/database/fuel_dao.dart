import '../models/fuel_record.dart';
import 'app_database.dart';

class FuelDao {
  /// 依里程、日期由小到大排序。
  Future<List<FuelRecord>> forVehicle(int vehicleId) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query(
      'fuel_records',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'odometer ASC, date ASC, id ASC',
    );
    return rows.map(FuelRecord.fromMap).toList();
  }

  Future<int> insert(FuelRecord r) async {
    final db = await AppDatabase.instance.db;
    return db.insert('fuel_records', r.toMap());
  }

  Future<void> update(FuelRecord r) async {
    final db = await AppDatabase.instance.db;
    await db
        .update('fuel_records', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.db;
    await db.delete('fuel_records', where: 'id = ?', whereArgs: [id]);
  }
}
