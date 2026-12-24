import 'converters.dart';
import 'enums.dart';

class FuelRecord {
  final int? id;
  final int vehicleId;
  final DateTime date;
  final int odometer;
  final FuelType fuelType;
  final double quantity; // 公升或度數
  final double unitPrice;
  final double totalAmount;
  final bool isFull;

  const FuelRecord({
    this.id,
    required this.vehicleId,
    required this.date,
    required this.odometer,
    required this.fuelType,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    required this.isFull,
  });

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'vehicle_id': vehicleId,
        'date': dateToDb(date),
        'odometer': odometer,
        'fuel_type': fuelType.name,
        'quantity': quantity,
        'unit_price': unitPrice,
        'total_amount': totalAmount,
        'is_full': isFull ? 1 : 0,
      };

  factory FuelRecord.fromMap(Map<String, Object?> m) => FuelRecord(
        id: m['id'] as int?,
        vehicleId: toInt(m['vehicle_id']),
        date: dateFromDb(m['date']),
        odometer: toInt(m['odometer']),
        fuelType: FuelType.parse(m['fuel_type'] as String?),
        quantity: toDouble(m['quantity']),
        unitPrice: toDouble(m['unit_price']),
        totalAmount: toDouble(m['total_amount']),
        isFull: toInt(m['is_full']) == 1,
      );
}
