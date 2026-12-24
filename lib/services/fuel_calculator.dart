import '../models/fuel_record.dart';

/// 一段油耗結算結果。
class FuelEfficiency {
  final double distanceKm;
  final double quantity;
  final double totalCost;
  final bool isElectric;

  const FuelEfficiency({
    required this.distanceKm,
    required this.quantity,
    required this.totalCost,
    required this.isElectric,
  });

  /// km/L 或 km/kWh。
  double get kmPerUnit => distanceKm / quantity;

  /// 每公里能源成本（元/km）。
  double get costPerKm => totalCost / distanceKm;

  String get unit => isElectric ? 'km/kWh' : 'km/L';

  String get text => '${kmPerUnit.toStringAsFixed(2)} $unit';
  String get costText => '${costPerKm.toStringAsFixed(2)} 元/km';
}

class FuelAnalysis {
  /// 以加滿紀錄 id 為 key 的「每次油耗」。
  final Map<int, FuelEfficiency> perRecord;

  /// 最近一次每次油耗。
  final FuelEfficiency? latest;

  /// 累計油耗（首筆紀錄至最新加滿紀錄）。
  final FuelEfficiency? cumulative;

  const FuelAnalysis({
    this.perRecord = const {},
    this.latest,
    this.cumulative,
  });
}

class FuelCalculator {
  static int _compare(FuelRecord a, FuelRecord b) {
    final c = a.odometer.compareTo(b.odometer);
    if (c != 0) return c;
    final d = a.date.compareTo(b.date);
    if (d != 0) return d;
    return (a.id ?? 0).compareTo(b.id ?? 0);
  }

  /// 計算油耗。
  ///
  /// 每次油耗：相鄰兩次「加滿」之間的里程差 ÷ 期間加注總量，
  /// 中間未加滿的紀錄併入下一次加滿結算。
  static FuelAnalysis analyze(List<FuelRecord> input) {
    final recs = [...input]..sort(_compare);
    final per = <int, FuelEfficiency>{};
    FuelEfficiency? latest;

    FuelRecord? anchor;
    var qty = 0.0;
    var cost = 0.0;
    for (final r in recs) {
      if (anchor == null) {
        if (r.isFull) anchor = r;
        continue;
      }
      qty += r.quantity;
      cost += r.totalAmount;
      if (r.isFull) {
        final dist = (r.odometer - anchor.odometer).toDouble();
        if (dist > 0 && qty > 0) {
          final eff = FuelEfficiency(
            distanceKm: dist,
            quantity: qty,
            totalCost: cost,
            isElectric: r.fuelType.isElectric,
          );
          if (r.id != null) per[r.id!] = eff;
          latest = eff;
        }
        anchor = r;
        qty = 0;
        cost = 0;
      }
    }

    // 累計油耗：首筆紀錄 → 最新加滿紀錄。
    FuelEfficiency? cumulative;
    var lastFullIdx = -1;
    for (var i = recs.length - 1; i > 0; i--) {
      if (recs[i].isFull) {
        lastFullIdx = i;
        break;
      }
    }
    if (lastFullIdx > 0) {
      final dist = (recs[lastFullIdx].odometer - recs.first.odometer).toDouble();
      var q = 0.0;
      var c = 0.0;
      for (var i = 1; i <= lastFullIdx; i++) {
        q += recs[i].quantity;
        c += recs[i].totalAmount;
      }
      if (dist > 0 && q > 0) {
        cumulative = FuelEfficiency(
          distanceKm: dist,
          quantity: q,
          totalCost: c,
          isElectric: recs[lastFullIdx].fuelType.isElectric,
        );
      }
    }

    return FuelAnalysis(perRecord: per, latest: latest, cumulative: cumulative);
  }
}
