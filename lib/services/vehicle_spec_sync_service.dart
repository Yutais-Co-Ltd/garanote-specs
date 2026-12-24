import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/enums.dart';
import '../models/vehicle_spec_catalog.dart';

class SpecCatalogRow {
  final String vehicleType;
  final String brand;
  final String model;
  final String trim;
  final int ymFrom;
  final int ymTo;
  final VehicleSpec spec;

  const SpecCatalogRow({
    this.vehicleType = 'car',
    required this.brand,
    required this.model,
    this.trim = '',
    required this.ymFrom,
    required this.ymTo,
    required this.spec,
  });

  factory SpecCatalogRow.fromJson(Map<String, dynamic> j) {
    final trimStr = (j['trim'] ?? j['variant'] ?? '').toString();
    final yFrom = (j['year_from'] is num) ? (j['year_from'] as num).toInt() : 1996;
    final yTo = (j['year_to'] is num) ? (j['year_to'] as num).toInt() : 2026;
    final ymF = (j['ym_from'] is num) ? (j['ym_from'] as num).toInt() : (yFrom * 100 + 1);
    final ymT = (j['ym_to'] is num) ? (j['ym_to'] as num).toInt() : (yTo * 100 + 12);

    return SpecCatalogRow(
      vehicleType: (j['vehicle_type'] ?? 'car').toString(),
      brand: (j['brand'] ?? '').toString(),
      model: (j['model'] ?? '').toString(),
      trim: trimStr,
      ymFrom: ymF,
      ymTo: ymT,
      spec: VehicleSpec(
        (j['body'] ?? '').toString(),
        (j['engine'] ?? '').toString(),
        (j['power'] ?? '').toString(),
        (j['drive'] ?? '').toString(),
        variant: trimStr.isEmpty ? null : trimStr,
        powerHint: (j['power_hint'] as String?)?.isEmpty == true
            ? null
            : j['power_hint'] as String?,
      ),
    );
  }
}

class VehicleSpecSyncService {
  VehicleSpecSyncService._();
  static final instance = VehicleSpecSyncService._();

  static const versionUrl =
      'https://raw.githubusercontent.com/Yutais-Co-Ltd/moto-helper-specs/main/version.json';
  static const catalogUrl =
      'https://raw.githubusercontent.com/Yutais-Co-Ltd/moto-helper-specs/main/vehicle_specs_1996_2026.json';

  static const _bundledAssetPath = 'assets/vehicle_specs_1996_2026.json';
  static const _bundledSeedRevision = 11;
  static const _prefSeedRevKey = 'vehicle_spec_bundled_seed_rev';
  static const _prefVersionKey = 'vehicle_spec_catalog_version';
  static const _prefLastCheckKey = 'vehicle_spec_catalog_last_check';

  Database? _db;
  bool _syncing = false;

  static String norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\-_+]'), '');

  static String brandKey(String brand) {
    final clean = brand
        .replaceAll('ë', 'e')
        .replaceAll('Ë', 'E')
        .replaceAll('ö', 'o')
        .replaceAll('Ö', 'O');
    final ascii = clean.replaceAll(RegExp(r'[^\x00-\x7F]'), '').trim();
    var k = norm(ascii.isNotEmpty ? ascii : clean).replaceAll(RegExp(r'[()]'), '');
    if (k.contains('ssangyong')) k = 'ssangyong';
    if (k == 'husqvarnahusqvarna') k = 'husqvarna';
    if (k == 'bmwmotorrad') k = 'bmw';
    return k;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE specs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_type TEXT NOT NULL DEFAULT 'car',
        brand_key TEXT NOT NULL,
        brand_raw TEXT NOT NULL,
        model TEXT NOT NULL,
        model_key TEXT NOT NULL,
        trim_name TEXT NOT NULL DEFAULT '',
        ym_from INTEGER NOT NULL,
        ym_to INTEGER NOT NULL,
        body TEXT NOT NULL,
        engine TEXT NOT NULL,
        power_output TEXT NOT NULL,
        drive TEXT NOT NULL,
        variant TEXT,
        power_hint TEXT
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_specs_type_brand_ym ON specs (vehicle_type, brand_key, ym_from, ym_to)');
    await db.execute(
        'CREATE INDEX idx_specs_type_brand_model ON specs (vehicle_type, brand_key, model_key)');
  }

  Future<Database> _openDb() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'vehicle_specs_catalog.db');
    _db = await openDatabase(
      path,
      version: 4,
      onCreate: (db, v) async => _createSchema(db),
      onUpgrade: (db, oldV, newV) async {
        await db.execute('DROP TABLE IF EXISTS specs');
        await _createSchema(db);
      },
    );
    await _ensureSeeded(_db!);
    return _db!;
  }

  Future<void> _ensureSeeded(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    final currentSeedRev = prefs.getInt(_prefSeedRevKey) ?? 0;
    final count =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM specs')) ??
            0;

    if (count > 0 && currentSeedRev >= _bundledSeedRevision) return;

    try {
      final raw = await rootBundle.loadString(_bundledAssetPath);
      final list = jsonDecode(raw) as List<dynamic>;
      final rows = <SpecCatalogRow>[
        for (final item in list)
          if (item is Map<String, dynamic>) SpecCatalogRow.fromJson(item),
      ];
      if (rows.isNotEmpty) {
        await _replaceAllRows(db, rows);
        await prefs.setInt(_prefSeedRevKey, _bundledSeedRevision);
      }
    } catch (_) {}
  }

  Future<void> _replaceAllRows(Database db, List<SpecCatalogRow> rows) async {
    await db.transaction((txn) async {
      await txn.delete('specs');
      final batch = txn.batch();
      for (final r in rows) {
        batch.insert('specs', {
          'vehicle_type': r.vehicleType,
          'brand_key': brandKey(r.brand),
          'brand_raw': r.brand,
          'model': r.model,
          'model_key': norm(r.model),
          'trim_name': r.trim,
          'ym_from': r.ymFrom,
          'ym_to': r.ymTo,
          'body': r.spec.body,
          'engine': r.spec.engine,
          'power_output': r.spec.powerOutput,
          'drive': r.spec.drive,
          'variant': r.spec.variant,
          'power_hint': r.spec.powerHint,
        });
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> initAndSyncInBackground({bool force = false}) async {
    await _openDb();
    if (_syncing) return;
    unawaited(_syncWorker(force: force));
  }

  Future<bool> syncNow() => _syncWorker(force: true);

  Future<bool> _syncWorker({bool force = false}) async {
    if (_syncing) return false;
    _syncing = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!force) {
        final lastMs = prefs.getInt(_prefLastCheckKey) ?? 0;
        if (DateTime.now().millisecondsSinceEpoch - lastMs <
            const Duration(hours: 12).inMilliseconds) {
          return false;
        }
      }
      await prefs.setInt(
          _prefLastCheckKey, DateTime.now().millisecondsSinceEpoch);

      final vRes = await http
          .get(Uri.parse(versionUrl))
          .timeout(const Duration(seconds: 6));
      if (vRes.statusCode != 200) return false;

      final vJson =
          jsonDecode(utf8.decode(vRes.bodyBytes)) as Map<String, dynamic>;
      final remoteVer = (vJson['version'] ?? '').toString();
      final currentVer = prefs.getString(_prefVersionKey) ?? '';
      if (remoteVer.isEmpty || (!force && remoteVer == currentVer)) {
        return false;
      }

      final cRes = await http
          .get(Uri.parse(catalogUrl))
          .timeout(const Duration(seconds: 20));
      if (cRes.statusCode != 200) return false;

      final list = jsonDecode(utf8.decode(cRes.bodyBytes)) as List<dynamic>;
      final rows = <SpecCatalogRow>[
        for (final item in list)
          if (item is Map<String, dynamic>) SpecCatalogRow.fromJson(item),
      ];
      if (rows.isEmpty) return false;

      final db = await _openDb();
      await _replaceAllRows(db, rows);
      await prefs.setString(_prefVersionKey, remoteVer);
      return true;
    } catch (_) {
      return false;
    } finally {
      _syncing = false;
    }
  }

  Future<List<String>> brandsOf(VehicleType type) async {
    final db = await _openDb();
    final rows = await db.query(
      'specs',
      distinct: true,
      columns: ['brand_raw'],
      where: 'vehicle_type = ?',
      whereArgs: [type.name],
    );
    return [
      for (final r in rows)
        if (((r['brand_raw'] as String?) ?? '').isNotEmpty)
          r['brand_raw'] as String,
    ];
  }

  /// 依廠牌與出廠年月 (YYYYMM) 精準篩選當月仍在售的獨立車型
  Future<List<String>> modelsOf(
    String brand, {
    int? year,
    int? month,
    VehicleType? type,
  }) async {
    final bk = brandKey(brand);
    if (bk.isEmpty) return const [];

    final db = await _openDb();
    final typeFilter = type != null ? ' AND vehicle_type = ?' : '';
    final typeArgs = type != null ? [type.name] : <Object?>[];

    late List rows;
    if (year != null && year >= 1990 && year <= 2030) {
      final ymMin = year * 100 + (month ?? 1);
      final ymMax = year * 100 + (month ?? 12);
      rows = await db.query(
        'specs',
        distinct: true,
        columns: ['model'],
        where:
            'brand_key = ? AND ym_from <= ? AND ym_to >= ?$typeFilter',
        whereArgs: [bk, ymMax, ymMin, ...typeArgs],
      );
    } else {
      rows = await db.query(
        'specs',
        distinct: true,
        columns: ['model'],
        where: 'brand_key = ?$typeFilter',
        whereArgs: [bk, ...typeArgs],
      );
    }

    final set = <String>{
      for (final r in rows)
        if (((r['model'] as String?) ?? '').isNotEmpty) r['model'] as String,
    };

    final list = set.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  Future<List<VehicleSpec>> lookupAll(
    String brand,
    String model, {
    int? year,
    int? month,
    VehicleType? type,
  }) async {
    final bk = brandKey(brand);
    final mk = norm(model);
    if (bk.isEmpty || mk.isEmpty) return const [];

    final db = await _openDb();
    final typeFilter = type != null ? ' AND vehicle_type = ?' : '';
    final typeArgs = type != null ? [type.name] : <Object?>[];

    late List rows;
    if (year != null && year >= 1990 && year <= 2030) {
      final ymMin = year * 100 + (month ?? 1);
      final ymMax = year * 100 + (month ?? 12);
      rows = await db.query(
        'specs',
        where:
            'brand_key = ? AND model_key = ? AND ym_from <= ? AND ym_to >= ?$typeFilter',
        whereArgs: [bk, mk, ymMax, ymMin, ...typeArgs],
      );
    } else {
      rows = await db.query(
        'specs',
        where: 'brand_key = ? AND model_key = ?$typeFilter',
        whereArgs: [bk, mk, ...typeArgs],
      );
    }

    if (rows.isEmpty && year != null && year >= 1990 && year <= 2030) {
      rows = await db.query(
        'specs',
        where: 'brand_key = ? AND model_key = ?$typeFilter',
        whereArgs: [bk, mk, ...typeArgs],
      );
    }

    if (rows.isNotEmpty) {
      return [
        for (final r in rows)
          VehicleSpec(
            (r['body'] as String?) ?? '',
            (r['engine'] as String?) ?? '',
            (r['power_output'] as String?) ?? '',
            (r['drive'] as String?) ?? '',
            variant: (r['trim_name'] as String?)?.isNotEmpty == true
                ? r['trim_name'] as String
                : r['variant'] as String?,
            powerHint: r['power_hint'] as String?,
          ),
      ];
    }

    return VehicleSpecCatalog.lookupAll(brand, model);
  }
}