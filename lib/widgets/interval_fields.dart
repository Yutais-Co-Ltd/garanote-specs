import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const monthOptions = <int>[1, 3, 6, 12, 18, 24, 36, 48, 60, 72, 84, 96, 120];

String monthsLabel(int m) =>
    (m >= 24 && m % 12 == 0) ? '${m ~/ 12}年' : '$m個月';

/// 「下次建議保養間隔里程」：前方有勾選框。
class KmIntervalField extends StatelessWidget {
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final TextEditingController controller;
  final String label;

  const KmIntervalField({
    super.key,
    required this.enabled,
    required this.onToggle,
    required this.controller,
    this.label = '下次建議保養間隔里程 (km)',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(value: enabled, onChanged: (v) => onToggle(v ?? false)),
        Expanded(
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
                labelText: label, border: const OutlineInputBorder()),
            validator: (v) {
              if (!enabled) return null;
              final n = int.tryParse(v?.trim() ?? '');
              return (n == null || n <= 0) ? '請輸入間隔里程' : null;
            },
          ),
        ),
      ],
    );
  }
}

/// 「下次保養間隔時間」：前方有勾選框，下拉選單含「自訂」。
class MonthsIntervalField extends StatefulWidget {
  final bool enabled;
  final int months;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onChanged;

  const MonthsIntervalField({
    super.key,
    required this.enabled,
    required this.months,
    required this.onToggle,
    required this.onChanged,
  });

  @override
  State<MonthsIntervalField> createState() => _MonthsIntervalFieldState();
}

class _MonthsIntervalFieldState extends State<MonthsIntervalField> {
  static const _customValue = -1;
  late bool _custom = !monthOptions.contains(widget.months);
  late final TextEditingController _controller =
      TextEditingController(text: _custom ? '${widget.months}' : '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Checkbox(
                value: widget.enabled,
                onChanged: (v) => widget.onToggle(v ?? false)),
            Expanded(
              child: DropdownButtonFormField<int>(
                key: ValueKey(_custom),
                initialValue: _custom ? _customValue : widget.months,
                decoration: const InputDecoration(
                    labelText: '下次保養間隔時間', border: OutlineInputBorder()),
                items: [
                  for (final m in monthOptions)
                    DropdownMenuItem(value: m, child: Text(monthsLabel(m))),
                  const DropdownMenuItem(
                      value: _customValue, child: Text('自訂')),
                ],
                onChanged: widget.enabled
                    ? (v) {
                        if (v == null) return;
                        if (v == _customValue) {
                          setState(() => _custom = true);
                          final n = int.tryParse(_controller.text);
                          if (n != null && n > 0) widget.onChanged(n);
                        } else {
                          setState(() => _custom = false);
                          widget.onChanged(v);
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
        if (_custom && widget.enabled)
          Padding(
            padding: const EdgeInsets.only(left: 48, top: 8),
            child: TextFormField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                  labelText: '自訂月數', border: OutlineInputBorder()),
              onChanged: (v) {
                final n = int.tryParse(v);
                if (n != null && n > 0) widget.onChanged(n);
              },
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                return (n == null || n <= 0) ? '請輸入月數' : null;
              },
            ),
          ),
      ],
    );
  }
}
