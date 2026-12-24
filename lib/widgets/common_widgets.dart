import 'package:material_ui/material_ui.dart';

import '../models/converters.dart';
import '../services/maintenance_calculator.dart';

Color levelColor(MaintenanceLevel l) => switch (l) {
      MaintenanceLevel.green => Colors.green,
      MaintenanceLevel.yellow => Colors.amber.shade700,
      MaintenanceLevel.red => Colors.red,
      MaintenanceLevel.tracking => Colors.blueGrey,
      MaintenanceLevel.none => Colors.grey,
    };

String levelLabel(MaintenanceLevel l) => switch (l) {
      MaintenanceLevel.green => '正常',
      MaintenanceLevel.yellow => '即將到期',
      MaintenanceLevel.red => '已逾期',
      MaintenanceLevel.tracking => '追蹤中',
      MaintenanceLevel.none => '尚無紀錄',
    };

/// 統計卡片。
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: t.labelMedium),
            const SizedBox(height: 4),
            Text(value,
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            if (subtitle != null) Text(subtitle!, style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// 綠／黃／紅狀態燈號。
class StatusDot extends StatelessWidget {
  final MaintenanceLevel level;
  const StatusDot(this.level, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 14,
        height: 14,
        decoration:
            BoxDecoration(color: levelColor(level), shape: BoxShape.circle),
      );
}

/// 狀態文字：剩餘里程與到期日（先到為準者排前），或已服役里程。
String statusText(MaintenanceStatus s) {
  switch (s.level) {
    case MaintenanceLevel.none:
      return '尚無保養紀錄';
    case MaintenanceLevel.tracking:
      final life = s.lifespanKm == null ? '' : '（前一次壽命 ${s.lifespanKm} km）';
      return '已服役 ${s.servedKm} km$life';
    default:
      final km = s.remainingKm == null
          ? null
          : (s.remainingKm! >= 0
              ? '剩餘 ${s.remainingKm} km'
              : '已超過 ${-s.remainingKm!} km');
      final time = s.dueDate == null
          ? null
          : (s.remainingDays! >= 0
              ? '剩 ${s.remainingDays} 天（${formatDate(s.dueDate!)} 到期）'
              : '已逾期 ${-s.remainingDays!} 天（${formatDate(s.dueDate!)}）');
      final parts = s.dominantIsKm ? [km, time] : [time, km];
      return parts.whereType<String>().join('・');
  }
}

/// 保養進度條（總覽與保養分頁使用）。
class MaintenanceProgressTile extends StatelessWidget {
  final MaintenanceStatus status;
  final VoidCallback? onTap;
  final bool showSystemPrefix;

  const MaintenanceProgressTile({
    super.key,
    required this.status,
    this.onTap,
    this.showSystemPrefix = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = levelColor(status.level);
    final hasBar = status.level == MaintenanceLevel.green ||
        status.level == MaintenanceLevel.yellow ||
        status.level == MaintenanceLevel.red;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusDot(status.level),
                const SizedBox(width: 8),
                Expanded(child: Text(status.type.name)),
                Flexible(
                  child: Text(statusText(status),
                      textAlign: TextAlign.end,
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (hasBar) ...[
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: status.progress,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
