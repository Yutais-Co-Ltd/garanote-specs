import 'package:flutter/foundation.dart';

import '../database/vehicle_dao.dart';
import '../models/vehicle.dart';

/// 全域狀態：車輛清單與目前選擇的車輛。
/// 任何資料異動後呼叫 [load]，各畫面會收到通知並重新讀取。
class AppState extends ChangeNotifier {
  final VehicleDao _vehicleDao = VehicleDao();

  List<Vehicle> vehicles = [];
  int? currentVehicleId;

  Vehicle? get current {
    for (final v in vehicles) {
      if (v.id == currentVehicleId) return v;
    }
    return null;
  }

  Future<void> load() async {
    vehicles = await _vehicleDao.all();
    if (current == null) {
      final defaults = vehicles.where((v) => v.isDefault);
      currentVehicleId = defaults.isNotEmpty
          ? defaults.first.id
          : (vehicles.isNotEmpty ? vehicles.first.id : null);
    }
    notifyListeners();
  }

  void select(int id) {
    currentVehicleId = id;
    notifyListeners();
  }
}

final AppState appState = AppState();
