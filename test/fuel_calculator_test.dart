import 'package:flutter_test/flutter_test.dart';
import 'package:garanote/models/enums.dart';
import 'package:garanote/models/fuel_record.dart';
import 'package:garanote/services/fuel_calculator.dart';

FuelRecord rec(int id, int odo, double qty, bool full,
        {FuelType fuel = FuelType.f95, double amount = 0}) =>
    FuelRecord(
      id: id,
      vehicleId: 1,
      date: DateTime(2026, 1, id),
      odometer: odo,
      fuelType: fuel,
      quantity: qty,
      unitPrice: 30,
      totalAmount: amount == 0 ? qty * 30 : amount,
      isFull: full,
    );

void main() {
  test('每次油耗：未加滿紀錄併入下一次加滿', () {
    final a = FuelCalculator.analyze([
      rec(1, 1000, 5, true),
      rec(2, 1100, 2, false),
      rec(3, 1200, 3, true),
    ]);
    expect(a.perRecord.length, 1);
    expect(a.perRecord[3]!.kmPerUnit, closeTo(40, 1e-9)); // 200km / 5L
    expect(a.latest!.costPerKm, closeTo(0.75, 1e-9)); // 150 元 / 200km
    expect(a.cumulative!.kmPerUnit, closeTo(40, 1e-9));
  });

  test('充電單位為 km/kWh', () {
    final a = FuelCalculator.analyze([
      rec(1, 0, 10, true, fuel: FuelType.charge),
      rec(2, 100, 20, true, fuel: FuelType.charge),
    ]);
    expect(a.latest!.unit, 'km/kWh');
    expect(a.latest!.kmPerUnit, closeTo(5, 1e-9));
  });

  test('紀錄不足時無油耗', () {
    final a = FuelCalculator.analyze([rec(1, 0, 10, true)]);
    expect(a.latest, isNull);
    expect(a.cumulative, isNull);
  });
}
