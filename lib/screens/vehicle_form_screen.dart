import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/brands.dart';
import '../models/enums.dart';
import '../models/vehicle.dart';
import '../models/vehicle_spec_catalog.dart';
import '../services/record_service.dart';
import '../services/vehicle_spec_sync_service.dart';

class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle;
  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  static const _otherOption = '其他／手動輸入';

  final _formKey = GlobalKey<FormState>();
  late VehicleType _type;
  late PowerType _power;
  late FuelType _fuel;
  late bool _isDefault;

  String? _brandChoice;
  String? _yearChoice;
  String? _monthChoice;
  String? _modelChoice;
  String? _trimChoice;

  bool _specEdited = false;
  List<String> _extraCatalogBrands = const [];
  List<String> _catalogModels = const [];
  List<VehicleSpec> _matchedVariants = const [];

  late final TextEditingController _name;
  late final TextEditingController _brandCustom;
  late final TextEditingController _yearCustom;
  late final TextEditingController _monthCustom;
  late final TextEditingController _modelCustom;
  late final TextEditingController _trimCustom;
  late final TextEditingController _plate;
  late final TextEditingController _engine;
  late final TextEditingController _odometer;
  late final TextEditingController _specBody;
  late final TextEditingController _specEngine;
  late final TextEditingController _specPowerOutput;
  late final TextEditingController _specDrive;

  List<String> get _yearOptions {
    final nowY = DateTime.now().year;
    return [for (int y = nowY; y >= 1996; y--) y.toString()];
  }

  List<String> get _monthOptions =>
      [for (int m = 1; m <= 12; m++) m.toString().padLeft(2, '0')];

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _type = v?.type ?? VehicleType.motorcycle;
    _power = v?.powerType ?? PowerType.gasoline;
    _fuel = v?.defaultFuel ?? FuelType.f95;
    _isDefault = v?.isDefault ?? false;

    _name = TextEditingController(text: v?.name ?? '');
    _plate = TextEditingController(text: v?.plate ?? '');
    _engine = TextEditingController(text: v?.engineNumber ?? '');
    _odometer = TextEditingController(text: (v?.odometer ?? 0).toString());
    _specBody = TextEditingController(text: v?.specBody ?? '');
    _specEngine = TextEditingController(text: v?.specEngine ?? '');
    _specPowerOutput = TextEditingController(text: v?.specTransmission ?? '');
    _specDrive = TextEditingController(text: v?.specDrive ?? '');
    _specEdited = [v?.specBody, v?.specEngine, v?.specTransmission, v?.specDrive]
        .any((e) => (e ?? '').isNotEmpty);

    // 初始化出廠年份 (YYYY)
    final initYear = v?.manufactureDate?.year ?? v?.year;
    if (initYear == null) {
      _yearChoice = null;
      _yearCustom = TextEditingController();
    } else if (_yearOptions.contains(initYear.toString())) {
      _yearChoice = initYear.toString();
      _yearCustom = TextEditingController();
    } else {
      _yearChoice = _otherOption;
      _yearCustom = TextEditingController(text: initYear.toString());
    }

    // 初始化出廠月份 (MM)
    final initMonth = v?.manufactureDate?.month;
    if (initMonth == null) {
      _monthChoice = null;
      _monthCustom = TextEditingController();
    } else {
      final mStr = initMonth.toString().padLeft(2, '0');
      _monthChoice = mStr;
      _monthCustom = TextEditingController();
    }

    // 初始化廠牌
    final brand = v?.brand ?? '';
    if (brand.isEmpty) {
      _brandChoice = null;
      _brandCustom = TextEditingController();
    } else if (_mergedBrandList(_type, const []).contains(brand)) {
      _brandChoice = brand;
      _brandCustom = TextEditingController();
    } else {
      _brandChoice = Brands.other;
      _brandCustom = TextEditingController(text: brand);
    }

    // 初始化型號與版本／等級（若舊資料為 "ES 300h"，可自動拆解或對應）
    final savedModel = v?.model ?? '';
    if (savedModel.isEmpty) {
      _modelChoice = null;
      _modelCustom = TextEditingController();
    } else {
      _modelChoice = _otherOption;
      _modelCustom = TextEditingController(text: savedModel);
    }
    _trimChoice = null;
    _trimCustom = TextEditingController();

    _brandCustom.addListener(_onManualInputChanged);
    _yearCustom.addListener(_reloadCatalogModels);
    _modelCustom.addListener(_onManualInputChanged);
    _reloadBrandsAndModels(initSavedBrand: brand, initSavedModel: savedModel);
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _brandCustom,
      _yearCustom,
      _monthCustom,
      _modelCustom,
      _trimCustom,
      _plate,
      _engine,
      _odometer,
      _specBody,
      _specEngine,
      _specPowerOutput,
      _specDrive,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _mergedBrandList(VehicleType type, List<String> extra) {
    final base = Brands.of(type);
    final seenKeys = <String>{
      for (final b in base) VehicleSpecSyncService.brandKey(b),
    };
    final merged = <String>[...base];
    for (final b in extra) {
      final k = VehicleSpecSyncService.brandKey(b);
      if (k.isNotEmpty && seenKeys.add(k)) {
        merged.add(b);
      }
    }
    return merged;
  }

  String get _brand => _brandChoice == Brands.other
      ? _brandCustom.text.trim()
      : (_brandChoice ?? '');

  int? get _parsedYear {
    final raw = _yearChoice == _otherOption
        ? _yearCustom.text.trim()
        : (_yearChoice ?? '');
    return int.tryParse(raw);
  }

  int? get _parsedMonth {
    final raw = _monthChoice == _otherOption
        ? _monthCustom.text.trim()
        : (_monthChoice ?? '');
    final m = int.tryParse(raw);
    if (m == null || m < 1 || m > 12) return null;
    return m;
  }

  String get _modelText => _modelChoice == _otherOption
      ? _modelCustom.text.trim()
      : (_modelChoice ?? '');

  String get _trimText => _trimChoice == _otherOption
      ? _trimCustom.text.trim()
      : (_trimChoice ?? '');

  Future<void> _reloadBrandsAndModels({
    String? initSavedBrand,
    String? initSavedModel,
  }) async {
    final extraBrands = await VehicleSpecSyncService.instance.brandsOf(_type);
    if (!mounted) return;
    final allBrands = _mergedBrandList(_type, extraBrands);
    setState(() {
      _extraCatalogBrands = extraBrands;
      if (initSavedBrand != null && initSavedBrand.isNotEmpty) {
        if (allBrands.contains(initSavedBrand)) {
          _brandChoice = initSavedBrand;
          _brandCustom.clear();
        }
      }
    });
    await _reloadCatalogModels(initSavedModel: initSavedModel);
  }

  Future<void> _reloadCatalogModels({String? initSavedModel}) async {
    final models = await VehicleSpecSyncService.instance
        .modelsOf(_brand, year: _parsedYear, month: _parsedMonth, type: _type);
    if (!mounted) return;
    setState(() {
      _catalogModels = models; if (_modelChoice != null && _modelChoice != _otherOption && !models.contains(_modelChoice)) { _modelChoice = null; _trimChoice = null; }
      if (initSavedModel != null && initSavedModel.isNotEmpty) {
        if (models.contains(initSavedModel)) {
          _modelChoice = initSavedModel;
          _modelCustom.clear();
        } else {
          // 若舊資料格式為「型號 + 空格 + 版本」（例如 "ES 300h"），自動拆出主型號與版本
          final matchedPrefix = models
              .where((m) => initSavedModel.startsWith('$m '))
              .toList()
            ..sort((a, b) => b.length.compareTo(a.length));
          if (matchedPrefix.isNotEmpty) {
            final baseModel = matchedPrefix.first;
            final remainTrim = initSavedModel.substring(baseModel.length).trim();
            _modelChoice = baseModel;
            _modelCustom.clear();
            _trimChoice = _otherOption;
            _trimCustom.text = remainTrim;
          } else {
            _modelChoice = _otherOption;
            _modelCustom.text = initSavedModel;
          }
        }
      }
    });
    await _refreshSpec();
  }

  void _onManualInputChanged() {
    _refreshSpec();
  }

  Future<void> _refreshSpec() async {
    final list = await VehicleSpecSyncService.instance
        .lookupAll(_brand, _modelText, year: _parsedYear, month: _parsedMonth, type: _type);
    if (!mounted) return;

    final trimNames = [
      for (final s in list)
        if ((s.variant ?? '').isNotEmpty) s.variant!,
    ];

    setState(() {
      _matchedVariants = list;
      if (_trimChoice != null &&
          _trimChoice != _otherOption &&
          !trimNames.contains(_trimChoice)) {
        _trimChoice = null;
      }
      if (_trimChoice == null && trimNames.length == 1) {
        _trimChoice = trimNames.first;
      }
      if (_specEdited) return;
      if (list.isEmpty) {
        _specBody.text = '';
        _specEngine.text = '';
        _specPowerOutput.text = '';
        _specDrive.text = '';
      } else {
        final matched = list.where((s) => s.variant == _trimChoice).toList();
        _applySpec(matched.isNotEmpty ? matched.first : list.first);
      }
    });
  }

  void _applySpec(VehicleSpec spec) {
    _specBody.text = spec.body;
    _specEngine.text = spec.engine;
    _specPowerOutput.text = spec.powerOutput;
    _specDrive.text = spec.drive;
    if (spec.powerHint != null) {
      final hint = spec.powerHint!.toLowerCase();
      for (final p in PowerType.values) {
        if (p.name.toLowerCase() == hint ||
            p.name.toLowerCase().contains(hint) ||
            p.label.toLowerCase().contains(hint)) {
          _power = p;
          _fuel = p.suggestedFuel;
          break;
        }
      }
    }
  }

  Future<void> _onModelPicked(String? m) async {
    setState(() {
      _modelChoice = m;
      _trimChoice = null;
      _trimCustom.clear();
      _specEdited = false;
    });
    await _refreshSpec();
  }

  void _onTrimPicked(String? t) {
    setState(() {
      _trimChoice = t;
      _specEdited = false;
      if (t != null && t != _otherOption) {
        final matched =
            _matchedVariants.where((s) => s.variant == t).toList();
        if (matched.isNotEmpty) {
          _applySpec(matched.first);
        }
      }
    });
  }

  Future<void> _handleReimport() async {
    final list = await VehicleSpecSyncService.instance
        .lookupAll(_brand, _modelText, year: _parsedYear, month: _parsedMonth, type: _type);
    if (!mounted) return;
    setState(() {
      _matchedVariants = list;
      _specEdited = false;
    });

    if (list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('查無此車型內建規格，請直接手動填寫')),
      );
      return;
    }

    final matched =
        list.where((s) => s.variant == _trimChoice).toList();
    setState(() => _applySpec(matched.isNotEmpty ? matched.first : list.first));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final y = _parsedYear;
    final m = _parsedMonth;
    final mfgDate = (y != null) ? DateTime(y, m ?? 1, 1) : null;
    final fullModel = [
      _modelText,
      if (_trimText.isNotEmpty) _trimText,
    ].join(' ').trim();

    await RecordService.saveVehicle(Vehicle(
      id: widget.vehicle?.id,
      type: _type,
      name: _name.text.trim(),
      plate: _plate.text.trim(),
      brand: _brand,
      model: fullModel,
      year: y,
      manufactureDate: mfgDate,
      engineNumber: _engine.text.trim(),
      powerType: _power,
      defaultFuel: _fuel,
      odometer: int.tryParse(_odometer.text.trim()) ?? 0,
      isDefault: _isDefault,
      specBody: _specBody.text.trim(),
      specEngine: _specEngine.text.trim(),
      specTransmission: _specPowerOutput.text.trim(),
      specDrive: _specDrive.text.trim(),
    ));
    nav.pop();
  }

  Widget _text(TextEditingController c, String label,
      {TextInputType? type,
      bool digits = false,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      keyboardType: type,
      inputFormatters: digits ? [FilteringTextInputFormatter.digitsOnly] : null,
      decoration:
          InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.vehicle != null;
    final brandItems = [
      ..._mergedBrandList(_type, _extraCatalogBrands),
      Brands.other,
    ];
    final validBrandChoice =
        (_brandChoice != null && brandItems.contains(_brandChoice))
            ? _brandChoice
            : null;

    final yearItems = [..._yearOptions, _otherOption];
    final validYearChoice =
        (_yearChoice != null && yearItems.contains(_yearChoice))
            ? _yearChoice
            : null;

    final monthItems = [..._monthOptions, _otherOption];
    final validMonthChoice =
        (_monthChoice != null && monthItems.contains(_monthChoice))
            ? _monthChoice
            : null;

    final modelItems = [..._catalogModels, _otherOption];
    final validModelChoice =
        (_modelChoice != null && modelItems.contains(_modelChoice))
            ? _modelChoice
            : null;

    final trimOptions = [
      for (final s in _matchedVariants)
        if ((s.variant ?? '').isNotEmpty) s.variant!,
    ];
    final trimItems = [...trimOptions, _otherOption];
    final validTrimChoice =
        (_trimChoice != null && trimItems.contains(_trimChoice))
            ? _trimChoice
            : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? '編輯車輛' : '新增車輛'),
        actions: [TextButton(onPressed: _save, child: const Text('儲存'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<VehicleType>(
              segments: [
                for (final t in VehicleType.values)
                  ButtonSegment(value: t, label: Text(t.label)),
              ],
              selected: {_type},
              onSelectionChanged: (s) {
                setState(() {
                  _type = s.first;
                  _brandChoice = null;
                  _modelChoice = null;
                  _trimChoice = null;
                  _modelCustom.clear();
                  _trimCustom.clear();
                });
                _reloadBrandsAndModels();
              },
            ),
            const SizedBox(height: 16),
            _text(_name, '車輛名稱',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '請輸入車輛名稱' : null),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('brand-${_type.name}-${brandItems.length}'),
              initialValue: validBrandChoice,
              isExpanded: true,
              decoration: const InputDecoration(
                  labelText: '廠牌', border: OutlineInputBorder()),
              items: [
                for (final b in brandItems)
                  DropdownMenuItem(value: b, child: Text(b)),
              ],
              onChanged: (b) {
                setState(() {
                  _brandChoice = b;
                  _modelChoice = null;
                  _trimChoice = null;
                  _modelCustom.clear();
                  _trimCustom.clear();
                  _specEdited = false;
                });
                _reloadCatalogModels();
              },
            ),
            if (validBrandChoice == Brands.other) ...[
              const SizedBox(height: 12),
              _text(_brandCustom, '自訂廠牌'),
            ],
            const SizedBox(height: 12),

            // 出廠年月：拆分為「出廠年份」與「出廠月份」兩個獨立欄位
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('year-$validYearChoice'),
                    initialValue: validYearChoice,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: '出廠年份 (YYYY)',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final y in yearItems)
                        DropdownMenuItem(
                          value: y,
                          child: Text(y == _otherOption ? y : '$y 年'),
                        ),
                    ],
                    onChanged: (y) {
                      setState(() => _yearChoice = y);
                      _reloadCatalogModels();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('month-$validMonthChoice'),
                    initialValue: validMonthChoice,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: '出廠月份 (MM)',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final m in monthItems)
                        DropdownMenuItem(
                          value: m,
                          child: Text(m == _otherOption ? '手動' : '$m 月'),
                        ),
                    ],
                    onChanged: (m) { setState(() => _monthChoice = m); _reloadCatalogModels(); },
                  ),
                ),
              ],
            ),
            if (validYearChoice == _otherOption) ...[
              const SizedBox(height: 12),
              _text(_yearCustom, '手動輸入出廠年份（例：1995）',
                  type: TextInputType.number, digits: true),
            ],
            if (validMonthChoice == _otherOption) ...[
              const SizedBox(height: 12),
              _text(_monthCustom, '手動輸入出廠月份（1～12）',
                  type: TextInputType.number, digits: true),
            ],
            const SizedBox(height: 12),

            // 獨立車型下拉選單
            DropdownButtonFormField<String>(
              key: ValueKey(
                  'model-${_type.name}-$_brand-${_catalogModels.length}-$_parsedYear'),
              initialValue: validModelChoice,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: '型號',
                border: const OutlineInputBorder(),
                helperText: _brand.isEmpty
                    ? '請先選擇廠牌以載入型號選單'
                    : (_catalogModels.isEmpty
                        ? '此廠牌／年份尚無內建型號，請選「其他／手動輸入」'
                        : '已依廠牌與年份載入 ${_catalogModels.length} 款獨立車型'),
              ),
              items: [
                for (final m in modelItems)
                  DropdownMenuItem(value: m, child: Text(m)),
              ],
              onChanged: _onModelPicked,
            ),
            if (validModelChoice == _otherOption) ...[
              const SizedBox(height: 12),
              _text(_modelCustom, '自訂型號'),
            ],
            const SizedBox(height: 12),

            // 版本／等級下拉選單（支援同型號不同引擎或同引擎不同配備等級）
            DropdownButtonFormField<String>(
              key: ValueKey(
                  'trim-${_type.name}-$_brand-$_modelText-${trimOptions.length}'),
              initialValue: validTrimChoice,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: '版本／等級（動力或配備等級）',
                border: const OutlineInputBorder(),
                helperText: trimOptions.isEmpty
                    ? '可選「其他／手動輸入」自訂等級（如：尊享版、旗艦版）'
                    : '此車型共有 ${trimOptions.length} 種動力／等級版本可選',
              ),
              items: [
                for (final t in trimItems)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: _onTrimPicked,
            ),
            if (validTrimChoice == _otherOption) ...[
              const SizedBox(height: 12),
              _text(_trimCustom, '自訂版本／等級（例：1.5T 尊享版、300h 旗艦版）'),
            ],
            const SizedBox(height: 12),

            _text(_plate, '車牌'),
            const SizedBox(height: 12),
            _text(_engine, '引擎號碼'),
            const SizedBox(height: 12),
            DropdownButtonFormField<PowerType>(
              key: ValueKey('power-${_power.name}'),
              initialValue: _power,
              isExpanded: true,
              decoration: const InputDecoration(
                  labelText: '動力類型', border: OutlineInputBorder()),
              items: [
                for (final p in PowerType.values)
                  DropdownMenuItem(value: p, child: Text(p.label)),
              ],
              onChanged: (p) {
                if (p == null) return;
                setState(() {
                  _power = p;
                  _fuel = p.suggestedFuel;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FuelType>(
              key: ValueKey(_fuel),
              initialValue: _fuel,
              decoration: const InputDecoration(
                  labelText: '預設燃料', border: OutlineInputBorder()),
              items: [
                for (final f in FuelType.values)
                  DropdownMenuItem(value: f, child: Text(f.label)),
              ],
              onChanged: (f) => setState(() => _fuel = f ?? _fuel),
            ),
            const SizedBox(height: 12),
            _text(_odometer, '目前總里程 (km)',
                type: TextInputType.number,
                digits: true,
                validator: (v) =>
                    int.tryParse(v?.trim() ?? '') == null ? '請輸入數字' : null),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('設為預設愛車'),
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text('基本車輛資訊與規格',
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      TextButton(
                        onPressed: _handleReimport,
                        child: const Text('重新帶入'),
                      ),
                    ]),
                    const Text('依廠牌、年份、型號與版本自動帶出（僅供參考），查無資料時可手動補充。',
                        style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 12),
                    for (final (c, label) in [
                      (_specBody, '車身型式'),
                      (_specEngine, '引擎型式／排氣量'),
                      (_specPowerOutput, '馬力／扭力'),
                      (_specDrive, '驅動方式'),
                    ]) ...[
                      TextFormField(
                        controller: c,
                        onChanged: (_) => _specEdited = true,
                        decoration: InputDecoration(
                            labelText: label,
                            border: const OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

