enum VehicleType {
  car('汽車'),
  motorcycle('機車');

  const VehicleType(this.label);
  final String label;

  static VehicleType parse(String? s) => VehicleType.values.firstWhere(
        (e) => e.name == s,
        orElse: () => VehicleType.motorcycle,
      );
}

enum PowerType {
  gasoline('汽油 Gasoline'),
  diesel('柴油 Diesel'),
  mhev('輕油電 MHEV'),
  hev('油電 HEV'),
  phev('插電式油電 PHEV'),
  ehev('油電 eHEV'),
  ev('純電 EV'),
  other('其他 Other');

  const PowerType(this.label);
  final String label;

  /// 相容舊資料（hybrid / electric）。
  static PowerType parse(String? s) {
    if (s == 'hybrid') return PowerType.hev;
    if (s == 'electric') return PowerType.ev;
    return PowerType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => PowerType.gasoline,
    );
  }

  /// 該動力類型建議的預設燃料。
  FuelType get suggestedFuel => switch (this) {
        PowerType.diesel => FuelType.superDiesel,
        PowerType.ev => FuelType.charge,
        _ => FuelType.f95,
      };
}

enum FuelType {
  f92('92'),
  f95('95'),
  f95plus('95+'),
  f98('98'),
  superDiesel('超柴'),
  charge('充電');

  const FuelType(this.label);
  final String label;

  bool get isElectric => this == FuelType.charge;

  /// 加注量單位（公升或度）。
  String get quantityUnit => isElectric ? '度' : '公升';

  /// 油耗單位。
  String get efficiencyUnit => isElectric ? 'km/kWh' : 'km/L';

  static FuelType parse(String? s) => FuelType.values.firstWhere(
        (e) => e.name == s,
        orElse: () => FuelType.f95,
      );
}

/// 零件追蹤模式。
enum TrackMode {
  cycle('週期保養件'),
  wear('非固定週期零件');

  const TrackMode(this.label);
  final String label;

  static TrackMode parse(String? s) => TrackMode.values.firstWhere(
        (e) => e.name == s,
        orElse: () => TrackMode.cycle,
      );
}
