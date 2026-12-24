import 'converters.dart';

class MaintenanceRecord {
  final int? id;
  final int vehicleId;
  final int maintenanceTypeId;
  final DateTime date;
  final int odometer;
  final String brand;
  final String model;
  final double quantity; // 數量
  final double unitPrice; // 單價
  final double labor; // 工資
  final double cost; // 總計 = 數量 × 單價 + 工資
  final int? nextIntervalKm; // null 表示不以里程提醒
  final int? nextIntervalMonths; // null 表示不以時間提醒
  final String note;

  const MaintenanceRecord({
    this.id,
    required this.vehicleId,
    required this.maintenanceTypeId,
    required this.date,
    required this.odometer,
    this.brand = '',
    this.model = '',
    this.quantity = 1,
    this.unitPrice = 0,
    this.labor = 0,
    this.cost = 0,
    this.nextIntervalKm,
    this.nextIntervalMonths,
    this.note = '',
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'vehicle_id': vehicleId,
        'maintenance_type_id': maintenanceTypeId,
        'date': dateToDb(date),
        'odometer': odometer,
        'brand': brand,
        'model': model,
        'quantity': quantity,
        'unit_price': unitPrice,
        'labor': labor,
        'cost': cost,
        'next_interval_km': nextIntervalKm,
        'next_interval_months': nextIntervalMonths,
        'note': note,
      };

  factory MaintenanceRecord.fromMap(Map<String, Object?> m) =>
      MaintenanceRecord(
        id: m['id'] as int?,
        vehicleId: toInt(m['vehicle_id']),
        maintenanceTypeId: toInt(m['maintenance_type_id']),
        date: dateFromDb(m['date']),
        odometer: toInt(m['odometer']),
        brand: (m['brand'] as String?) ?? '',
        model: (m['model'] as String?) ?? '',
        quantity: (m['quantity'] as num?)?.toDouble() ?? 1,
        unitPrice: toDouble(m['unit_price']),
        labor: toDouble(m['labor']),
        cost: toDouble(m['cost']),
        nextIntervalKm: m['next_interval_km'] as int?,
        nextIntervalMonths: m['next_interval_months'] as int?,
        note: (m['note'] as String?) ?? '',
      );
}
