import '../models/maintenance_record.dart';
import '../models/maintenance_type.dart';
import '../models/enums.dart';

enum MaintenanceLevel { none, tracking, green, yellow, red }

class MaintenanceStatus {
  final MaintenanceType type;
  final MaintenanceRecord? latest;
  final MaintenanceRecord? previous;
  final MaintenanceLevel level;
  final double progress; // 0~1，先到達者的耗用比例
  final int? remainingKm;
  final DateTime? dueDate;
  final int? remainingDays;
  final bool dominantIsKm; // 由里程還是時間先到門檻
  final int? servedKm; // 目前已服役里程
  final int? lifespanKm; // 前一次零件的實際使用壽命

  const MaintenanceStatus({
    required this.type,
    this.latest,
    this.previous,
    required this.level,
    this.progress = 0,
    this.remainingKm,
    this.dueDate,
    this.remainingDays,
    this.dominantIsKm = true,
    this.servedKm,
    this.lifespanKm,
  });

  /// 需要在首頁提醒（黃燈或紅燈）。
  bool get needsAttention =>
      level == MaintenanceLevel.yellow || level == MaintenanceLevel.red;
}

DateTime addMonths(DateTime d, int months) {
  final total = d.month - 1 + months;
  final y = d.year + total ~/ 12;
  final m = total % 12 + 1;
  final lastDay = DateTime(y, m + 1, 0).day;
  return DateTime(y, m, d.day > lastDay ? lastDay : d.day);
}

class MaintenanceCalculator {
  /// 為每個零件計算最新狀態。
  ///
  /// - 週期保養件：依紀錄的「間隔里程」與「間隔時間」分別計算耗用比例，
  ///   以先到達者為準；≥100% 紅燈、≥80% 黃燈，其餘綠燈。
  /// - 非固定週期零件（或未勾選任何間隔）：不設上限、不亮紅燈，
  ///   僅計算目前已服役里程與前一次壽命。
  static List<MaintenanceStatus> build({
    required List<MaintenanceType> types,
    required List<MaintenanceRecord> records, // 需為里程由大到小
    required int currentOdometer,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);

    return types.map((t) {
      final recs =
          records.where((r) => r.maintenanceTypeId == t.id).toList();
      if (recs.isEmpty) {
        return MaintenanceStatus(type: t, level: MaintenanceLevel.none);
      }
      final latest = recs.first;
      final previous = recs.length > 1 ? recs[1] : null;
      final served = currentOdometer - latest.odometer;
      final lifespan =
          previous == null ? null : latest.odometer - previous.odometer;

      final cyc = t.trackMode == TrackMode.cycle;
      final km = cyc && (latest.nextIntervalKm ?? 0) > 0
          ? latest.nextIntervalKm
          : null;
      final months = cyc && (latest.nextIntervalMonths ?? 0) > 0
          ? latest.nextIntervalMonths
          : null;

      if (km == null && months == null) {
        return MaintenanceStatus(
          type: t,
          latest: latest,
          previous: previous,
          level: MaintenanceLevel.tracking,
          servedKm: served < 0 ? 0 : served,
          lifespanKm: lifespan,
        );
      }

      double? kmRatio;
      int? remKm;
      if (km != null) {
        kmRatio = served / km;
        remKm = km - served;
      }
      double? timeRatio;
      DateTime? due;
      int? remDays;
      if (months != null) {
        final start = DateTime(latest.date.year, latest.date.month, latest.date.day);
        due = addMonths(start, months);
        final total = due.difference(start).inDays;
        final elapsed = today.difference(start).inDays;
        timeRatio = total <= 0 ? 1.0 : elapsed / total;
        remDays = due.difference(today).inDays;
      }
      final dominantKm =
          kmRatio != null && (timeRatio == null || kmRatio >= timeRatio);
      final ratio = dominantKm ? kmRatio : timeRatio!;
      final level = ratio >= 1
          ? MaintenanceLevel.red
          : ratio >= 0.8
              ? MaintenanceLevel.yellow
              : MaintenanceLevel.green;
      return MaintenanceStatus(
        type: t,
        latest: latest,
        previous: previous,
        level: level,
        progress: ratio.clamp(0.0, 1.0),
        remainingKm: remKm,
        dueDate: due,
        remainingDays: remDays,
        dominantIsKm: dominantKm,
        servedKm: served < 0 ? 0 : served,
        lifespanKm: lifespan,
      );
    }).toList();
  }
}
