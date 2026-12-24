import 'package:flutter_test/flutter_test.dart';
import 'package:garanote/models/enums.dart';
import 'package:garanote/models/maintenance_record.dart';
import 'package:garanote/models/maintenance_type.dart';
import 'package:garanote/services/maintenance_calculator.dart';

MaintenanceRecord rec(int odo, DateTime date, {int? km, int? months}) =>
    MaintenanceRecord(
      id: odo,
      vehicleId: 1,
      maintenanceTypeId: 1,
      date: date,
      odometer: odo,
      nextIntervalKm: km,
      nextIntervalMonths: months,
    );

void main() {
  const cycle = MaintenanceType(id: 1, name: '機油');
  const wear = MaintenanceType(id: 1, name: '李仔串', trackMode: TrackMode.wear);
  final now = DateTime(2026, 6, 1);

  MaintenanceStatus one(MaintenanceType t, List<MaintenanceRecord> r, int cur) =>
      MaintenanceCalculator.build(
              types: [t], records: r, currentOdometer: cur, now: now)
          .first;

  test('里程與時間先到為準：時間先到', () {
    // 里程 1000/5000 = 20%，時間 5 個月/6 個月 ≈ 83% → 黃燈、時間主導
    final s = one(cycle, [rec(10000, DateTime(2026, 1, 1), km: 5000, months: 6)], 11000);
    expect(s.level, MaintenanceLevel.yellow);
    expect(s.dominantIsKm, isFalse);
    expect(s.remainingKm, 4000);
  });

  test('里程超過即紅燈', () {
    final s = one(cycle, [rec(10000, DateTime(2026, 5, 1), km: 3000, months: 12)], 13500);
    expect(s.level, MaintenanceLevel.red);
    expect(s.dominantIsKm, isTrue);
  });

  test('兩者皆不勾選：追蹤中，不提醒', () {
    final s = one(cycle, [rec(10000, DateTime(2020, 1, 1))], 90000);
    expect(s.level, MaintenanceLevel.tracking);
    expect(s.servedKm, 80000);
  });

  test('非固定週期零件：不亮紅燈並計算前次壽命', () {
    final s = one(
        wear,
        [
          rec(50000, DateTime(2025, 1, 1), km: 1000),
          rec(20000, DateTime(2022, 1, 1)),
        ],
        60000);
    expect(s.level, MaintenanceLevel.tracking);
    expect(s.servedKm, 10000);
    expect(s.lifespanKm, 30000);
  });

  test('addMonths 處理月底', () {
    expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
  });
}
