import '../models/vehicle.dart';
import 'app_database.dart';

class VehicleDao {
  Future<List<Vehicle>> all() async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('vehicles', orderBy: 'is_default DESC, id ASC');
    return rows.map(Vehicle.fromMap).toList();
  }

  Future<Vehicle?> byId(int id) async {
    final db = await AppDatabase.instance.db;
    final rows = await db.query('vehicles', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Vehicle.fromMap(rows.first);
  }

  /// 新增車輛；第一台車自動成為預設愛車。
  Future<int> insert(Vehicle v) async {
    final db = await AppDatabase.instance.db;
    return db.transaction((txn) async {
      final count = (await txn.rawQuery('SELECT COUNT(*) c FROM vehicles'))
          .first['c'] as int;
      final makeDefault = v.isDefault || count == 0;
      if (makeDefault) await txn.update('vehicles', {'is_default': 0});
      final map = v.toMap()..['is_default'] = makeDefault ? 1 : 0;
      return txn.insert('vehicles', map);
    });
  }

  Future<void> update(Vehicle v) async {
    final db = await AppDatabase.instance.db;
    await db.transaction((txn) async {
      if (v.isDefault) {
        await txn.update('vehicles', {'is_default': 0},
            where: 'id != ?', whereArgs: [v.id]);
      }
      await txn.update('vehicles', v.toMap(),
          where: 'id = ?', whereArgs: [v.id]);
    });
  }

  Future<void> updateOdometer(int id, int odometer) async {
    final db = await AppDatabase.instance.db;
    await db.update('vehicles', {'odometer': odometer},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setDefault(int id) async {
    final db = await AppDatabase.instance.db;
    await db.transaction((txn) async {
      await txn.update('vehicles', {'is_default': 0});
      await txn.update('vehicles', {'is_default': 1},
          where: 'id = ?', whereArgs: [id]);
    });
  }

  /// 刪除車輛（相關加油與保養紀錄一併刪除）；若刪除預設車則改以最早一台為預設。
  Future<void> delete(int id) async {
    final db = await AppDatabase.instance.db;
    await db.transaction((txn) async {
      await txn.delete('vehicles', where: 'id = ?', whereArgs: [id]);
      final hasDefault = (await txn.rawQuery(
                  'SELECT COUNT(*) c FROM vehicles WHERE is_default = 1'))
              .first['c'] as int >
          0;
      if (!hasDefault) {
        await txn.rawUpdate(
            'UPDATE vehicles SET is_default = 1 WHERE id = (SELECT MIN(id) FROM vehicles)');
      }
    });
  }
}
