import '../models/enums.dart';

class PartTemplate {
  final String name;
  final TrackMode mode;
  final int km; // 0 代表不限里程或非固定週期
  final int? months;
  const PartTemplate(this.name, this.mode, {this.km = 0, this.months});
}

class SystemTemplate {
  final String name;
  final List<PartTemplate> parts;
  const SystemTemplate(this.name, this.parts);
}

/// 汽機車初始保養系統與零件模板（對齊「系統與零件管理」試算表）
class MaintenanceTemplates {
  static List<SystemTemplate> of(VehicleType t) =>
      t == VehicleType.car ? car : motorcycle;

  static const motorcycle = <SystemTemplate>[
    SystemTemplate('引擎系統', [
      PartTemplate('機油', TrackMode.cycle, km: 2000, months: 6),
      PartTemplate('機油洩油螺絲', TrackMode.wear),
      PartTemplate('機油洩油螺絲墊片', TrackMode.wear),
      PartTemplate('火星塞', TrackMode.cycle, km: 10000),
      PartTemplate('高壓線圈', TrackMode.wear),
      PartTemplate('空氣濾網', TrackMode.cycle, km: 5000),
    ]),
    SystemTemplate('冷卻系統', [
      PartTemplate('水箱精', TrackMode.cycle, km: 20000, months: 24),
    ]),
    SystemTemplate('傳動系統', [
      PartTemplate('齒輪油', TrackMode.cycle, km: 2000, months: 6),
      PartTemplate('齒輪油螺絲', TrackMode.wear),
      PartTemplate('齒輪油螺絲墊片', TrackMode.wear),
      PartTemplate('皮帶', TrackMode.cycle, km: 15000),
      PartTemplate('碗公', TrackMode.wear),
      PartTemplate('普利盤', TrackMode.wear),
      PartTemplate('楓葉盤', TrackMode.wear),
      PartTemplate('普利珠', TrackMode.cycle, km: 15000),
    ]),
    SystemTemplate('剎車系統', [
      PartTemplate('剎車油', TrackMode.cycle, km: 20000, months: 24),
      PartTemplate('來令片', TrackMode.wear),
      PartTemplate('剎車碟盤', TrackMode.wear),
    ]),
    SystemTemplate('電力系統', [
      PartTemplate('電瓶', TrackMode.cycle, km: 20000, months: 24),
      PartTemplate('保險絲', TrackMode.wear),
    ]),
    SystemTemplate('照明系統', [
      PartTemplate('近燈', TrackMode.wear),
      PartTemplate('遠燈', TrackMode.wear),
      PartTemplate('霧燈', TrackMode.wear),
      PartTemplate('方向燈', TrackMode.wear),
    ]),
    SystemTemplate('輪胎與懸吊', [
      PartTemplate('輪胎', TrackMode.wear),
      PartTemplate('避震器', TrackMode.wear),
    ]),
    SystemTemplate('清潔系統', [
      PartTemplate('洗車', TrackMode.wear),
    ]),
  ];

  static const car = <SystemTemplate>[
    SystemTemplate('引擎系統', [
      PartTemplate('機油', TrackMode.cycle, km: 5000, months: 6),
      PartTemplate('機油濾芯', TrackMode.cycle, km: 5000, months: 6),
      PartTemplate('機油洩油螺絲', TrackMode.wear),
      PartTemplate('機油洩油螺絲墊片', TrackMode.wear),
      PartTemplate('火星塞', TrackMode.cycle, km: 40000),
      PartTemplate('高壓線圈(考爾)', TrackMode.wear),
      PartTemplate('空氣濾網', TrackMode.cycle, km: 20000, months: 12),
    ]),
    SystemTemplate('冷卻系統', [
      PartTemplate('水箱精', TrackMode.cycle, km: 40000, months: 36),
      PartTemplate('節溫器', TrackMode.wear),
    ]),
    SystemTemplate('傳動系統', [
      PartTemplate('變速箱油', TrackMode.cycle, km: 40000, months: 36),
      PartTemplate('變速箱油底殼', TrackMode.wear),
      PartTemplate('變速箱濾網', TrackMode.cycle, km: 40000, months: 36),
      PartTemplate('差速器油', TrackMode.cycle, km: 40000, months: 36),
    ]),
    SystemTemplate('轉向系統', [
      PartTemplate('動力方向盤油', TrackMode.cycle, km: 40000, months: 36),
    ]),
    SystemTemplate('剎車系統', [
      PartTemplate('剎車油', TrackMode.cycle, km: 40000, months: 24),
      PartTemplate('來令片', TrackMode.wear),
      PartTemplate('剎車碟盤', TrackMode.wear),
    ]),
    SystemTemplate('電力系統', [
      PartTemplate('電瓶', TrackMode.cycle, km: 40000, months: 36),
      PartTemplate('保險絲', TrackMode.wear),
    ]),
    SystemTemplate('照明系統', [
      PartTemplate('近燈', TrackMode.wear),
      PartTemplate('遠燈', TrackMode.wear),
      PartTemplate('霧燈', TrackMode.wear),
      PartTemplate('方向燈', TrackMode.wear),
    ]),
    SystemTemplate('空調系統', [
      PartTemplate('冷氣濾芯', TrackMode.cycle, km: 15000, months: 12),
    ]),
    SystemTemplate('輪胎與懸吊', [
      PartTemplate('輪胎', TrackMode.wear),
      PartTemplate('輪框', TrackMode.wear),
      PartTemplate('胎壓感知器', TrackMode.wear),
      PartTemplate('避震器', TrackMode.wear),
    ]),
    SystemTemplate('清潔系統', [
      PartTemplate('雨刷精', TrackMode.wear),
      PartTemplate('洗車', TrackMode.wear),
    ]),
  ];
}