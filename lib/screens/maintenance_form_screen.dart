import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/converters.dart';
import '../models/enums.dart';
import '../models/maintenance_record.dart';
import '../models/maintenance_system.dart';
import '../models/maintenance_type.dart';
import '../models/vehicle.dart';
import '../services/record_service.dart';
import '../widgets/interval_fields.dart';
import '../widgets/vehicle_widgets.dart';

class MaintenanceFormScreen extends StatefulWidget {
  final Vehicle vehicle;
  final List<MaintenanceType> types;
  final List<MaintenanceSystem> systems;
  final MaintenanceType? presetType;
  final MaintenanceRecord? record;

  const MaintenanceFormScreen({
    super.key,
    required this.vehicle,
    required this.types,
    required this.systems,
    this.presetType,
    this.record,
  });

  @override
  State<MaintenanceFormScreen> createState() => _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends State<MaintenanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date;
  int? _typeId;
  bool _kmOn = false;
  bool _monthsOn = false;
  int _months = 6;
  late final TextEditingController _odo;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _qty;
  late final TextEditingController _price;
  late final TextEditingController _labor;
  late final TextEditingController _interval;
  late final TextEditingController _note;

  MaintenanceType? _typeById(int? id) {
    for (final t in widget.types) {
      if (t.id == id) return t;
    }
    return null;
  }

  String _num(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _date = r?.date ?? DateTime.now();
    _typeId = r?.maintenanceTypeId ??
        widget.presetType?.id ??
        (widget.types.isNotEmpty ? widget.types.first.id : null);
    _odo = TextEditingController(
        text: (r?.odometer ?? widget.vehicle.odometer).toString());
    _brand = TextEditingController(text: r?.brand ?? '');
    _model = TextEditingController(text: r?.model ?? '');
    _qty = TextEditingController(text: _num(r?.quantity ?? 1));
    _price = TextEditingController(text: r == null ? '' : _num(r.unitPrice));
    _labor = TextEditingController(text: _num(r?.labor ?? 0));
    _note = TextEditingController(text: r?.note ?? '');
    _interval = TextEditingController();
    if (r != null) {
      _kmOn = r.nextIntervalKm != null;
      _interval.text = '${r.nextIntervalKm ?? ''}';
      _monthsOn = r.nextIntervalMonths != null;
      _months = r.nextIntervalMonths ?? 6;
    } else {
      _applyTypeDefaults();
    }
  }

  /// 依零件預設帶入間隔；非固定週期零件不設提醒。
  void _applyTypeDefaults() {
    final t = _typeById(_typeId);
    final cyc = t?.trackMode == TrackMode.cycle;
    _kmOn = cyc && (t?.defaultIntervalKm ?? 0) > 0;
    _interval.text = _kmOn ? '${t!.defaultIntervalKm}' : '';
    _monthsOn = cyc && t?.defaultIntervalMonths != null;
    _months = t?.defaultIntervalMonths ?? 6;
  }

  @override
  void dispose() {
    for (final c in [_odo, _brand, _model, _qty, _price, _labor, _interval, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  double _d(TextEditingController c, [double def = 0]) =>
      double.tryParse(c.text.trim()) ?? def;

  double get _total => _d(_qty, 1) * _d(_price) + _d(_labor);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final cyc = _typeById(_typeId)?.trackMode == TrackMode.cycle;
    await RecordService.saveMaintenance(MaintenanceRecord(
      id: widget.record?.id,
      vehicleId: widget.vehicle.id!,
      maintenanceTypeId: _typeId!,
      date: _date,
      odometer: int.parse(_odo.text.trim()),
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      quantity: _d(_qty, 1),
      unitPrice: _d(_price),
      labor: _d(_labor),
      cost: _total,
      nextIntervalKm: cyc && _kmOn ? int.tryParse(_interval.text.trim()) : null,
      nextIntervalMonths: cyc && _monthsOn ? _months : null,
      note: _note.text.trim(),
    ));
    nav.pop();
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final ok = await confirmDialog(context,
        title: '刪除紀錄', message: '確定要刪除這筆保養紀錄嗎？');
    if (!ok) return;
    await RecordService.deleteMaintenance(widget.record!.id!);
    nav.pop();
  }

  Widget _numField(TextEditingController c, String label,
      {String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration:
          InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final systemName = {for (final s in widget.systems) s.id: s.name};
    final type = _typeById(_typeId);
    final cyc = type?.trackMode == TrackMode.cycle;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.record == null ? '新增保養紀錄' : '編輯保養紀錄'),
        actions: [
          if (widget.record != null)
            IconButton(
                tooltip: '刪除',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline)),
          TextButton(onPressed: _save, child: const Text('儲存')),
        ],
      ),
      body: widget.types.isEmpty
          ? const Center(child: Text('請先到保養分頁新增主系統與零件'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('車輛：${widget.vehicle.name}',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _typeId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: '保養零件', border: OutlineInputBorder()),
                    items: [
                      for (final t in widget.types)
                        DropdownMenuItem(
                          value: t.id,
                          child: Text(
                              '${systemName[t.systemId] ?? '其他'} › ${t.name}'),
                        ),
                    ],
                    onChanged: (id) => setState(() {
                      _typeId = id;
                      if (widget.record == null) _applyTypeDefaults();
                    }),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final d = await pickDate(context, _date);
                      if (d != null) setState(() => _date = d);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                          labelText: '日期',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today)),
                      child: Text(formatDate(_date)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _odo,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                        labelText: '保養里程 (km)', border: OutlineInputBorder()),
                    validator: (v) =>
                        int.tryParse(v?.trim() ?? '') == null ? '請輸入里程' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: TextFormField(
                        controller: _brand,
                        decoration: const InputDecoration(
                            labelText: '耗材品牌', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _model,
                        decoration: const InputDecoration(
                            labelText: '耗材型號', border: OutlineInputBorder()),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: _numField(_qty, '數量', validator: (v) {
                        final n = double.tryParse(v?.trim() ?? '');
                        return (n == null || n <= 0) ? '請輸入數量' : null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _numField(_price, '單價（元）')),
                    const SizedBox(width: 8),
                    Expanded(child: _numField(_labor, '工資（元）')),
                  ]),
                  const SizedBox(height: 8),
                  ListenableBuilder(
                    listenable: Listenable.merge([_qty, _price, _labor]),
                    builder: (context, _) {
                      final t = _total;
                      return Card(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        child: ListTile(
                          title: const Text('總計'),
                          subtitle: const Text('數量 × 單價 + 工資'),
                          trailing: Text('${_num(double.parse(t.toStringAsFixed(2)))} 元',
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  if (cyc) ...[
                    const Text('下次保養提醒（可單選或雙選，先到為準；皆不勾選則不提醒）',
                        style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 8),
                    KmIntervalField(
                      enabled: _kmOn,
                      onToggle: (v) => setState(() => _kmOn = v),
                      controller: _interval,
                    ),
                    const SizedBox(height: 12),
                    MonthsIntervalField(
                      key: ValueKey('months-$_typeId'),
                      enabled: _monthsOn,
                      months: _months,
                      onToggle: (v) => setState(() => _monthsOn = v),
                      onChanged: (m) => _months = m,
                    ),
                  ] else
                    const Text('此為非固定週期零件：不設到期提醒，僅記錄更換日期與里程。',
                        style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _note,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: '備註', border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
    );
  }
}
