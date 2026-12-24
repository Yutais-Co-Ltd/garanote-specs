import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/converters.dart';
import '../models/enums.dart';
import '../models/fuel_record.dart';
import '../models/vehicle.dart';
import '../services/record_service.dart';
import '../widgets/vehicle_widgets.dart';

enum _Field { qty, price, total }

class FuelFormScreen extends StatefulWidget {
  final Vehicle vehicle;
  final FuelRecord? record;
  const FuelFormScreen({super.key, required this.vehicle, this.record});

  @override
  State<FuelFormScreen> createState() => _FuelFormScreenState();
}

class _FuelFormScreenState extends State<FuelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date;
  late FuelType _fuel;
  late bool _isFull;
  late final TextEditingController _odo;
  late final TextEditingController _qty;
  late final TextEditingController _price;
  late final TextEditingController _total;

  /// 依編輯先後記錄欄位，最久未編輯者會被自動計算。
  final List<_Field> _touched = [];

  String _fmt(double v, int decimals) {
    var s = v.toStringAsFixed(decimals);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _date = r?.date ?? DateTime.now();
    _fuel = r?.fuelType ?? widget.vehicle.defaultFuel; // 預設帶入該車預設燃料
    _isFull = r?.isFull ?? true;
    _odo = TextEditingController(
        text: (r?.odometer ?? widget.vehicle.odometer).toString());
    _qty = TextEditingController(text: r == null ? '' : _fmt(r.quantity, 2));
    _price = TextEditingController(text: r == null ? '' : _fmt(r.unitPrice, 2));
    _total = TextEditingController(text: r == null ? '' : _fmt(r.totalAmount, 0));
  }

  @override
  void dispose() {
    for (final c in [_odo, _qty, _price, _total]) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrl(_Field f) => switch (f) {
        _Field.qty => _qty,
        _Field.price => _price,
        _Field.total => _total,
      };

  double? _val(_Field f) {
    final d = double.tryParse(_ctrl(f).text.trim());
    return (d != null && d > 0) ? d : null;
  }

  /// 公升數、單價、總金額：輸入任意兩欄即自動計算第三欄。
  void _onEdit(_Field edited) {
    _touched
      ..remove(edited)
      ..add(edited);
    if (_val(edited) == null) return;
    final others = _Field.values.where((e) => e != edited).toList();
    final empty = others.where((e) => _val(e) == null).toList();
    _Field target;
    if (empty.length == 2) {
      return; // 只有一欄有值
    } else if (empty.length == 1) {
      target = empty.first;
    } else {
      // 兩欄皆有值：重算最久未編輯的那一欄（同為未編輯時依 總金額 → 單價 → 加注量）。
      const pref = [_Field.total, _Field.price, _Field.qty];
      others.sort((a, b) {
        final c = _touched.indexOf(a).compareTo(_touched.indexOf(b));
        return c != 0 ? c : pref.indexOf(a).compareTo(pref.indexOf(b));
      });
      target = others.first;
    }
    final q = _val(_Field.qty);
    final p = _val(_Field.price);
    final t = _val(_Field.total);
    switch (target) {
      case _Field.total:
        _total.text = _fmt(q! * p!, 0);
      case _Field.price:
        _price.text = _fmt(t! / q!, 2);
      case _Field.qty:
        _qty.text = _fmt(t! / p!, 2);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final qty = double.parse(_qty.text.trim());
    final total = double.parse(_total.text.trim());
    final price = double.tryParse(_price.text.trim()) ?? (total / qty);
    await RecordService.saveFuel(FuelRecord(
      id: widget.record?.id,
      vehicleId: widget.vehicle.id!,
      date: _date,
      odometer: int.parse(_odo.text.trim()),
      fuelType: _fuel,
      quantity: qty,
      unitPrice: price,
      totalAmount: total,
      isFull: _isFull,
    ));
    nav.pop();
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final ok = await confirmDialog(context,
        title: '刪除紀錄', message: '確定要刪除這筆加油紀錄嗎？');
    if (!ok) return;
    await RecordService.deleteFuel(widget.record!.id!);
    nav.pop();
  }

  String? _positive(String? v, String label) {
    final d = double.tryParse(v?.trim() ?? '');
    return (d == null || d <= 0) ? '請輸入$label' : null;
  }

  @override
  Widget build(BuildContext context) {
    final unit = _fuel.quantityUnit;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.record == null ? '新增加油紀錄' : '編輯加油紀錄'),
        actions: [
          if (widget.record != null)
            IconButton(
                tooltip: '刪除',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline)),
          TextButton(onPressed: _save, child: const Text('儲存')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('車輛：${widget.vehicle.name}',
                style: Theme.of(context).textTheme.titleSmall),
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
                  labelText: '當下里程 (km)', border: OutlineInputBorder()),
              validator: (v) =>
                  int.tryParse(v?.trim() ?? '') == null ? '請輸入里程' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FuelType>(
              initialValue: _fuel,
              decoration: const InputDecoration(
                  labelText: '燃料種類', border: OutlineInputBorder()),
              items: [
                for (final f in FuelType.values)
                  DropdownMenuItem(value: f, child: Text(f.label)),
              ],
              onChanged: (f) => setState(() => _fuel = f ?? _fuel),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('加注量、單價、總金額：輸入任兩欄，第三欄會自動計算',
                  style: TextStyle(fontSize: 12)),
            ),
            TextFormField(
              controller: _qty,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                  labelText: '加注量（$unit）', border: const OutlineInputBorder()),
              onChanged: (_) => _onEdit(_Field.qty),
              validator: (v) => _positive(v, '加注量'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                  labelText: '單價（元/${_fuel.isElectric ? '度' : '公升'}）',
                  border: const OutlineInputBorder()),
              onChanged: (_) => _onEdit(_Field.price),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _total,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: '總金額（元）', border: OutlineInputBorder()),
              onChanged: (_) => _onEdit(_Field.total),
              validator: (v) => _positive(v, '總金額'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_fuel.isElectric ? '已充飽' : '已加滿'),
              subtitle: const Text('未加滿的紀錄會併入下一次加滿一起計算油耗'),
              value: _isFull,
              onChanged: (v) => setState(() => _isFull = v),
            ),
          ],
        ),
      ),
    );
  }
}
