import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/enums.dart';
import 'maintenance_templates.dart';

/// 本地 SQLite 資料庫（moto_helper.db）。
///
/// 版本紀錄：
/// - v1：初版（四張資料表）
/// - v2：車牌與規格欄位、主系統＞零件架構、保養費用明細與時間間隔
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _version = 2;

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'moto_helper.db');
    return openDatabase(
      path,
      version: _version,
      onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database d, int version) async {
    await d.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        name TEXT NOT NULL,
        plate TEXT NOT NULL DEFAULT '',
        brand TEXT NOT NULL DEFAULT '',
        model TEXT NOT NULL DEFAULT '',
        year INTEGER,
        manufacture_date TEXT,
        engine_number TEXT NOT NULL DEFAULT '',
        power_type TEXT NOT NULL,
        default_fuel TEXT NOT NULL,
        odometer INTEGER NOT NULL DEFAULT 0,
        is_default INTEGER NOT NULL DEFAULT 0,
        spec_body TEXT NOT NULL DEFAULT '',
        spec_engine TEXT NOT NULL DEFAULT '',
        spec_transmission TEXT NOT NULL DEFAULT '',
        spec_drive TEXT NOT NULL DEFAULT ''
      )''');
    await d.execute('''
      CREATE TABLE fuel_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        odometer INTEGER NOT NULL,
        fuel_type TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        total_amount REAL NOT NULL,
        is_full INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
      )''');
    await d.execute('''
      CREATE TABLE maintenance_systems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        vehicle_type TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )''');
    await d.execute('''
      CREATE TABLE maintenance_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        default_interval_km INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        system_id INTEGER,
        vehicle_type TEXT NOT NULL DEFAULT 'motorcycle',
        track_mode TEXT NOT NULL DEFAULT 'cycle',
        pinned INTEGER NOT NULL DEFAULT 0,
        default_interval_months INTEGER
      )''');
    await d.execute('''
      CREATE TABLE maintenance_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        maintenance_type_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        odometer INTEGER NOT NULL,
        brand TEXT NOT NULL DEFAULT '',
        model TEXT NOT NULL DEFAULT '',
        cost REAL NOT NULL DEFAULT 0,
        next_interval_km INTEGER,
        note TEXT NOT NULL DEFAULT '',
        quantity REAL NOT NULL DEFAULT 1,
        unit_price REAL NOT NULL DEFAULT 0,
        labor REAL NOT NULL DEFAULT 0,
        next_interval_months INTEGER,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE,
        FOREIGN KEY (maintenance_type_id) REFERENCES maintenance_types (id) ON DELETE CASCADE
      )''');
    await d.execute(
        'CREATE INDEX idx_fuel_vehicle ON fuel_records (vehicle_id, odometer)');
    await d.execute(
        'CREATE INDEX idx_maint_vehicle ON maintenance_records (vehicle_id, maintenance_type_id)');

    await seedTemplate(d, VehicleType.motorcycle);
    await seedTemplate(d, VehicleType.car);
  }

  /// v1 → v2：保留所有舊資料。
  Future<void> _onUpgrade(Database d, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _upgradeToV2(d);
  }

  Future<void> _upgradeToV2(Database d) async {
    // 車輛：車牌、規格、動力類型改名。
    for (final col in [
      'plate',
      'spec_body',
      'spec_engine',
      'spec_transmission',
      'spec_drive',
    ]) {
      await d.execute(
          "ALTER TABLE vehicles ADD COLUMN $col TEXT NOT NULL DEFAULT ''");
    }
    await d.execute(
        "UPDATE vehicles SET power_type = 'hev' WHERE power_type = 'hybrid'");
    await d.execute(
        "UPDATE vehicles SET power_type = 'ev' WHERE power_type = 'electric'");

    // 保養：主系統表與零件欄位。
    await d.execute('''
      CREATE TABLE maintenance_systems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        vehicle_type TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )''');
    await d.execute('ALTER TABLE maintenance_types ADD COLUMN system_id INTEGER');
    await d.execute(
        "ALTER TABLE maintenance_types ADD COLUMN vehicle_type TEXT NOT NULL DEFAULT 'motorcycle'");
    await d.execute(
        "ALTER TABLE maintenance_types ADD COLUMN track_mode TEXT NOT NULL DEFAULT 'cycle'");
    await d.execute(
        'ALTER TABLE maintenance_types ADD COLUMN pinned INTEGER NOT NULL DEFAULT 0');
    await d.execute(
        'ALTER TABLE maintenance_types ADD COLUMN default_interval_months INTEGER');

    // 保養紀錄：費用明細與時間間隔。
    await d.execute(
        'ALTER TABLE maintenance_records ADD COLUMN quantity REAL NOT NULL DEFAULT 1');
    await d.execute(
        'ALTER TABLE maintenance_records ADD COLUMN unit_price REAL NOT NULL DEFAULT 0');
    await d.execute(
        'ALTER TABLE maintenance_records ADD COLUMN labor REAL NOT NULL DEFAULT 0');
    await d.execute(
        'ALTER TABLE maintenance_records ADD COLUMN next_interval_months INTEGER');
    await d.execute('UPDATE maintenance_records SET unit_price = cost');

    // 舊的 11 個保養類型視為機車零件，歸入對應主系統。
    await seedTemplate(d, VehicleType.motorcycle);

    // 不在範本內的舊（自訂）類型放入「其他」系統。
    final orphans = await d.query('maintenance_types',
        columns: ['id'], where: 'system_id IS NULL');
    if (orphans.isNotEmpty) {
      final sysId = await d.insert('maintenance_systems', {
        'name': '其他',
        'vehicle_type': VehicleType.motorcycle.name,
        'sort_order': 99,
      });
      await d.update('maintenance_types', {'system_id': sysId},
          where: 'system_id IS NULL');
    }

    // 建立汽車範本，並把汽車的舊保養紀錄改指向同名的汽車零件。
    await seedTemplate(d, VehicleType.car);
    const matched = '''
      SELECT c.id FROM maintenance_types c
      JOIN maintenance_types o ON o.id = maintenance_records.maintenance_type_id
      WHERE c.vehicle_type = 'car' AND c.name = o.name LIMIT 1''';
    await d.execute('''
      UPDATE maintenance_records
      SET maintenance_type_id = ($matched)
      WHERE vehicle_id IN (SELECT id FROM vehicles WHERE type = 'car')
        AND EXISTS ($matched)''');
  }

  /// 寫入某車種的預設主系統與零件；若已有同名且尚未歸屬系統的零件則沿用（升級用）。
  static Future<void> seedTemplate(DatabaseExecutor d, VehicleType t) async {
    var partOrder = 0;
    var sysOrder = 0;
    for (final sys in MaintenanceTemplates.of(t)) {
      final sysId = await d.insert('maintenance_systems', {
        'name': sys.name,
        'vehicle_type': t.name,
        'sort_order': sysOrder++,
      });
      for (final p in sys.parts) {
        final existing = await d.query(
          'maintenance_types',
          columns: ['id'],
          where: 'name = ? AND vehicle_type = ? AND system_id IS NULL',
          whereArgs: [p.name, t.name],
          limit: 1,
        );
        final values = <String, Object?>{
          'system_id': sysId,
          'vehicle_type': t.name,
          'track_mode': p.mode.name,
          'default_interval_months': p.months,
          'sort_order': partOrder++,
        };
        if (existing.isNotEmpty) {
          await d.update('maintenance_types', values,
              where: 'id = ?', whereArgs: [existing.first['id']]);
        } else {
          await d.insert('maintenance_types', {
            ...values,
            'name': p.name,
            'default_interval_km': p.km,
          });
        }
      }
    }
  }
}
