import 'converters.dart';
import 'enums.dart';

class Vehicle {
  final int? id;
  final VehicleType type;
  final String name; // 車輛暱稱
  final String plate; // 車牌
  final String brand;
  final String model;
  final int? year;
  final DateTime? manufactureDate;
  final String engineNumber;
  final PowerType powerType;
  final FuelType defaultFuel;
  final int odometer;
  final bool isDefault;
  final String specBody; // 車身型式
  final String specEngine; // 引擎型式／排氣量
  final String specTransmission; // 變速箱
  final String specDrive; // 驅動方式

  const Vehicle({
    this.id,
    required this.type,
    required this.name,
    this.plate = '',
    this.brand = '',
    this.model = '',
    this.year,
    this.manufactureDate,
    this.engineNumber = '',
    this.powerType = PowerType.gasoline,
    this.defaultFuel = FuelType.f95,
    this.odometer = 0,
    this.isDefault = false,
    this.specBody = '',
    this.specEngine = '',
    this.specTransmission = '',
    this.specDrive = '',
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'type': type.name,
        'name': name,
        'plate': plate,
        'brand': brand,
        'model': model,
        'year': year,
        'manufacture_date':
            manufactureDate == null ? null : dateToDb(manufactureDate!),
        'engine_number': engineNumber,
        'power_type': powerType.name,
        'default_fuel': defaultFuel.name,
        'odometer': odometer,
        'is_default': isDefault ? 1 : 0,
        'spec_body': specBody,
        'spec_engine': specEngine,
        'spec_transmission': specTransmission,
        'spec_drive': specDrive,
      };

  factory Vehicle.fromMap(Map<String, Object?> m) => Vehicle(
        id: m['id'] as int?,
        type: VehicleType.parse(m['type'] as String?),
        name: (m['name'] as String?) ?? '',
        plate: (m['plate'] as String?) ?? '',
        brand: (m['brand'] as String?) ?? '',
        model: (m['model'] as String?) ?? '',
        year: m['year'] as int?,
        manufactureDate: dateFromDbOrNull(m['manufacture_date']),
        engineNumber: (m['engine_number'] as String?) ?? '',
        powerType: PowerType.parse(m['power_type'] as String?),
        defaultFuel: FuelType.parse(m['default_fuel'] as String?),
        odometer: toInt(m['odometer']),
        isDefault: toInt(m['is_default']) == 1,
        specBody: (m['spec_body'] as String?) ?? '',
        specEngine: (m['spec_engine'] as String?) ?? '',
        specTransmission: (m['spec_transmission'] as String?) ?? '',
        specDrive: (m['spec_drive'] as String?) ?? '',
      );

  String get subtitle {
    final parts = [brand, model, if (year != null) '$year 年式']
        .where((e) => e.isNotEmpty)
        .join(' ');
    return parts.isEmpty ? type.label : parts;
  }
}
