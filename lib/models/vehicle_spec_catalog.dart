class VehicleSpec {
  final String body; // 車身型式
  final String engine; // 引擎型式／排氣量
  final String powerOutput; // 馬力／扭力（對應資料庫 specTransmission 欄位）
  final String drive; // 驅動方式
  final String? variant; // 車型版本名稱（多版本時供挑選）
  final String? powerHint; // 動力類型提示（gasoline / hybrid / diesel / electric）

  const VehicleSpec(
    this.body,
    this.engine,
    this.powerOutput,
    this.drive, {
    this.variant,
    this.powerHint,
  });

  String get transmission => powerOutput;
}

class _Entry {
  final String brand;
  final String displayModel; // 下拉選單顯示的標準型號名稱
  final List<String> keys;
  final VehicleSpec spec;
  const _Entry(this.brand, this.displayModel, this.keys, this.spec);
}

/// 台灣常見汽機車基本規格摘要（支援型號選單與同車系多版本挑選，僅供參考）。
class VehicleSpecCatalog {
  static String _n(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[\s\-_+]'), '');

  static const _entries = <_Entry>[
    // Lexus 凌志
    _Entry(
      'Lexus',
      'NX 200',
      ['nx200'],
      VehicleSpec(
        '運動休旅車',
        '2.0L (1987cc) 直列四缸自然進氣',
        '173 ps / 21.0 kgm',
        '前輪驅動',
        variant: 'NX 200（菁英版／豪華版）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Lexus',
      'NX 250',
      ['nx250'],
      VehicleSpec(
        '運動休旅車',
        '2.5L (2487cc) 直列四缸自然進氣',
        '205 ps / 24.6 kgm',
        '前輪驅動',
        variant: 'NX 250（豪華版／頂級版）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Lexus',
      'NX 350h',
      ['nx350h'],
      VehicleSpec(
        '運動休旅車',
        '2.5L (2487cc) Hybrid 油電複合動力',
        '綜效 243 ps（引擎 190 ps / 24.4 kgm）',
        '前輪驅動',
        variant: 'NX 350h 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Lexus',
      'NX 350',
      ['nx350'],
      VehicleSpec(
        '運動休旅車',
        '2.4L (2393cc) 直列四缸渦輪增壓',
        '279 ps / 43.8 kgm',
        '全時四輪驅動',
        variant: 'NX 350（F Sport／Overtrail）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Lexus',
      'NX 450h+',
      ['nx450h'],
      VehicleSpec(
        '運動休旅車',
        '2.5L (2487cc) PHEV 插電式油電複合動力',
        '綜效 309 ps',
        '四輪驅動',
        variant: 'NX 450h+ 插電式油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Lexus',
      'UX 300h',
      ['ux300h'],
      VehicleSpec(
        '跨界休旅車',
        '2.0L (1987cc) Hybrid 油電複合動力',
        '綜效 199 hp（引擎 155 hp / 19.2 kgm）',
        '前輪驅動',
        variant: 'UX 300h 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Lexus',
      'UX 200',
      ['ux200'],
      VehicleSpec(
        '跨界休旅車',
        '2.0L (1987cc) 直列四缸自然進氣',
        '173 ps / 20.8 kgm',
        '前輪驅動',
        variant: 'UX 200 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Lexus',
      'RX 350h',
      ['rx350h'],
      VehicleSpec(
        '豪華休旅車',
        '2.5L (2487cc) Hybrid 油電複合動力',
        '綜效 250 hp（引擎 190 hp / 24.4 kgm）',
        '前輪驅動／四輪驅動',
        variant: 'RX 350h 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Lexus',
      'RX 350',
      ['rx350'],
      VehicleSpec(
        '豪華休旅車',
        '2.4L (2393cc) 直列四缸渦輪增壓',
        '279 ps / 43.8 kgm',
        '前輪驅動／四輪驅動',
        variant: 'RX 350 渦輪汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Lexus',
      'ES 200',
      ['es200'],
      VehicleSpec(
        '中大型轎車',
        '2.0L (1987cc) 直列四缸自然進氣',
        '173 ps / 21.0 kgm',
        '前輪驅動',
        variant: 'ES 200 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Lexus',
      'ES 300h',
      ['es300h'],
      VehicleSpec(
        '中大型轎車',
        '2.5L (2487cc) Hybrid 油電複合動力',
        '綜效 218 ps',
        '前輪驅動',
        variant: 'ES 300h 油電版',
        powerHint: 'hybrid',
      ),
    ),

    // Ford 福特
    _Entry(
      'Ford',
      'Territory',
      ['territory'],
      VehicleSpec(
        '休旅車',
        '1.5L 渦輪油電複合動力 (Per4mance Hybrid)',
        '綜效 245 ps / 55.6 kgm',
        '前輪驅動',
        variant: '1.5T Per4mance Hybrid 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Ford',
      'Territory',
      ['territory'],
      VehicleSpec(
        '休旅車',
        '1.5L EcoBoost 渦輪增壓汽油',
        '163 ps / 25.5 kgm',
        '前輪驅動',
        variant: '1.5T 渦輪汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Ford',
      'Kuga',
      ['kuga'],
      VehicleSpec(
        '休旅車',
        '1.5L EcoBoost 渦輪增壓',
        '180 ps / 26.3 kgm',
        '前輪驅動',
        variant: '1.5T 渦輪汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Ford',
      'Kuga',
      ['kuga'],
      VehicleSpec(
        '休旅車',
        '2.0L EcoBoost 雙渦流渦輪增壓',
        '250 ps / 38.7 kgm',
        '智慧型四輪驅動',
        variant: '2.0T AWD 性能版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Ford',
      'Focus',
      ['focus'],
      VehicleSpec(
        '掀背車／旅行車',
        '1.5L EcoBoost 渦輪增壓',
        '182 ps / 24.5 kgm',
        '前輪驅動',
        variant: '1.5T 渦輪汽油版',
        powerHint: 'gasoline',
      ),
    ),

    // Toyota 豐田
    _Entry(
      'Toyota',
      'Corolla Cross',
      ['corollacross', 'cc'],
      VehicleSpec(
        '休旅車',
        '1.8L 自然進氣汽油',
        '140 ps / 17.5 kgm',
        '前輪驅動',
        variant: '1.8L 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Toyota',
      'Corolla Cross',
      ['corollacross', 'cc'],
      VehicleSpec(
        '休旅車',
        '1.8L Hybrid 油電複合動力',
        '綜效 122 ps',
        '前輪驅動',
        variant: '1.8L Hybrid 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Toyota',
      'Corolla Altis',
      ['corollaaltis', 'altis', 'corolla'],
      VehicleSpec(
        '轎車',
        '1.8L 自然進氣汽油',
        '140 ps / 17.5 kgm',
        '前輪驅動',
        variant: '1.8L 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Toyota',
      'Corolla Altis',
      ['corollaaltis', 'altis', 'corolla'],
      VehicleSpec(
        '轎車',
        '1.8L Hybrid 油電複合動力',
        '綜效 122 ps',
        '前輪驅動',
        variant: '1.8L Hybrid 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Toyota',
      'Corolla Altis',
      ['corollaaltis', 'altis', 'corolla'],
      VehicleSpec(
        '轎車',
        '2.0L Dynamic Force 自然進氣',
        '170 ps / 20.4 kgm',
        '前輪驅動',
        variant: '2.0L GR Sport 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Toyota',
      'RAV4',
      ['rav4'],
      VehicleSpec(
        '休旅車',
        '2.0L Dynamic Force 自然進氣',
        '173 ps / 20.7 kgm',
        '前輪驅動',
        variant: '2.0L 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Toyota',
      'RAV4',
      ['rav4'],
      VehicleSpec(
        '休旅車',
        '2.5L Dynamic Force Hybrid 油電',
        '綜效 218 ps（四驅 222 ps）',
        '前輪驅動／E-Four 四驅',
        variant: '2.5L Hybrid 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Toyota',
      'Yaris',
      ['yaris'],
      VehicleSpec(
        '掀背車',
        '1.5L 自然進氣',
        '107 ps / 14.3 kgm',
        '前輪驅動',
        powerHint: 'gasoline',
      ),
    ),

    // Honda 本田
    _Entry(
      'Honda',
      'CR-V',
      ['crv'],
      VehicleSpec(
        '休旅車',
        '1.5L VTEC Turbo 渦輪增壓',
        '193 ps / 24.8 kgm',
        '前輪驅動',
        variant: '1.5T 渦輪汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Honda',
      'Civic',
      ['civic'],
      VehicleSpec(
        '掀背車',
        '2.0L e:HEV 油電複合動力',
        '馬達 184 ps / 32.1 kgm',
        '前輪驅動',
        variant: '2.0L e:HEV 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Honda',
      'Fit',
      ['fit'],
      VehicleSpec(
        '掀背車',
        '1.5L 自然進氣',
        '121 ps / 14.8 kgm',
        '前輪驅動',
        variant: '1.5L 汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Honda',
      'Fit',
      ['fit'],
      VehicleSpec(
        '掀背車',
        '1.5L e:HEV 油電複合動力',
        '馬達 109 ps / 25.8 kgm',
        '前輪驅動',
        variant: '1.5L e:HEV 油電版',
        powerHint: 'hybrid',
      ),
    ),

    // Mazda / Nissan / Hyundai / Tesla
    _Entry(
      'Mazda',
      'CX-5',
      ['cx5'],
      VehicleSpec(
        '休旅車',
        '2.0L SKYACTIV-G 自然進氣',
        '165 ps / 21.7 kgm',
        '前輪驅動',
        variant: '2.0L 自然進氣版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Mazda',
      'CX-5',
      ['cx5'],
      VehicleSpec(
        '休旅車',
        '2.5L SKYACTIV-G 渦輪增壓',
        '230 ps / 42.8 kgm',
        'i-ACTIV AWD 四輪驅動',
        variant: '2.5T 渦輪四驅版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Mazda',
      'Mazda3',
      ['mazda3'],
      VehicleSpec(
        '轎車／掀背車',
        '2.0L SKYACTIV-G',
        '165 ps / 21.7 kgm',
        '前輪驅動',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Nissan',
      'X-Trail',
      ['xtrail'],
      VehicleSpec(
        '休旅車',
        '1.5L VC-Turbo 輕油電',
        '204 ps / 30.6 kgm',
        '前輪驅動',
        variant: '1.5T 輕油電版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Nissan',
      'X-Trail',
      ['xtrail'],
      VehicleSpec(
        '休旅車',
        '1.5L e-POWER 增程式電驅',
        '綜效 213 ps / 53.5 kgm',
        'e-4ORCE 電子四驅',
        variant: 'e-POWER 電子四驅版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Nissan',
      'Sentra',
      ['sentra'],
      VehicleSpec(
        '轎車',
        '1.6L 自然進氣',
        '138 ps / 17.2 kgm',
        '前輪驅動',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Hyundai',
      'Tucson L',
      ['tucsonl', 'tucson'],
      VehicleSpec(
        '休旅車',
        '1.6L 渦輪增壓汽油',
        '180 ps / 27.0 kgm',
        '前輪驅動',
        variant: '1.6T 渦輪汽油版',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Hyundai',
      'Tucson L',
      ['tucsonl', 'tucson'],
      VehicleSpec(
        '休旅車',
        '1.6L 渦輪油電複合動力',
        '綜效 230 ps / 35.7 kgm',
        '前輪驅動',
        variant: '1.6T Turbo Hybrid 油電版',
        powerHint: 'hybrid',
      ),
    ),
    _Entry(
      'Tesla',
      'Model 3',
      ['model3'],
      VehicleSpec(
        '轎車',
        '純電動馬達',
        '約 283～460 hp',
        '後輪驅動／全輪驅動',
        powerHint: 'electric',
      ),
    ),
    _Entry(
      'Tesla',
      'Model Y',
      ['modely'],
      VehicleSpec(
        '休旅車',
        '純電動馬達',
        '約 299～456 hp',
        '後輪驅動／全輪驅動',
        powerHint: 'electric',
      ),
    ),

    // 機車
    _Entry(
      'SYM',
      '全新迪爵 125',
      ['全新迪爵125', '全新迪爵', '迪爵', 'duke'],
      VehicleSpec(
        '速克達',
        '124.9cc 單缸氣冷四行程（雙火星塞）',
        '9.6 ps / 1.06 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'SYM',
      'JET SL / SL+',
      ['jetsl', 'jet'],
      VehicleSpec(
        '速克達',
        '125cc 單缸水冷四行程',
        '12.9 ps / 1.18 kgm',
        '後輪驅動（皮帶）',
        variant: 'JET SL 125',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'SYM',
      'JET SL / SL+',
      ['jetsl', 'jet'],
      VehicleSpec(
        '速克達',
        '158cc 單缸水冷四行程',
        '15.0～16.3 ps / 1.48～1.50 kgm',
        '後輪驅動（皮帶）',
        variant: 'JET SL+ 158',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'SYM',
      'DRGBT',
      ['drgbt', 'drg'],
      VehicleSpec(
        '速克達',
        '158cc 單缸水冷四行程',
        '15.6 ps / 1.54 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Yamaha',
      '勁戰 Cygnus Gryphus',
      ['勁戰cygnusgryphus', 'cygnus', 'gryphus', '勁戰'],
      VehicleSpec(
        '速克達',
        '125cc 單缸水冷四行程',
        '12.0 ps / 1.14 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Yamaha',
      'BWS',
      ['bws'],
      VehicleSpec(
        '速克達',
        '125cc 單缸水冷四行程',
        '12.0 ps / 1.14 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Yamaha',
      'Force 2.0 / Augur',
      ['force20augur', 'force', 'augur'],
      VehicleSpec(
        '速克達',
        '155cc 單缸水冷四行程',
        '14.7 ps / 1.41 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Yamaha',
      'MT-07',
      ['mt07'],
      VehicleSpec(
        '街車',
        '689cc 並列雙缸水冷',
        '73.4 ps / 6.8 kgm',
        '鏈條傳動',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Kymco',
      'Racing S',
      ['racings', 'racing'],
      VehicleSpec(
        '速克達',
        '125cc／150cc 單缸水冷四行程',
        '11.8～13.6 ps / 1.07～1.30 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Kymco',
      'Many 125',
      ['many125', 'many'],
      VehicleSpec(
        '速克達',
        '125cc 單缸四行程',
        '9.8 ps / 0.98 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Honda',
      'PCX 160',
      ['pcx160', 'pcx'],
      VehicleSpec(
        '速克達',
        '160cc 單缸水冷四行程',
        '15.8 ps / 1.50 kgm',
        '後輪驅動（皮帶）',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Honda',
      'CBR150R',
      ['cbr150r', 'cbr150'],
      VehicleSpec(
        '跑車',
        '150cc 單缸水冷四行程',
        '17.1 ps / 1.47 kgm',
        '6 速手排',
        powerHint: 'gasoline',
      ),
    ),
    _Entry(
      'Gogoro',
      'Gogoro 系列',
      ['gogoro系列', 'gogoro', 's2', 'viva', 'pulse'],
      VehicleSpec(
        '電動速克達',
        '電動馬達',
        '約 8.5～12.0 hp',
        '後輪驅動',
        powerHint: 'electric',
      ),
    ),
  ];

  /// 依廠牌取得不重複的型號下拉清單（依字母排序）。
  static List<String> modelsOf(String brand) {
    final b = _n(brand);
    if (b.isEmpty) return const [];
    final set = <String>{};
    for (final e in _entries) {
      if (b.contains(_n(e.brand))) {
        set.add(e.displayModel);
      }
    }
    final list = set.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  /// 依廠牌與型號查詢所有符合的車型版本（優先精準比對，再比對車系前綴）。
  static List<VehicleSpec> lookupAll(String brand, String model) {
    final b = _n(brand);
    final m = _n(model);
    if (b.isEmpty || m.isEmpty) return const [];

    final direct = <VehicleSpec>[
      for (final e in _entries)
        if (b.contains(_n(e.brand)) && _n(e.displayModel) == m) e.spec,
    ];
    if (direct.isNotEmpty) return direct;

    final exact = <VehicleSpec>[];
    final prefix = <VehicleSpec>[];

    for (final e in _entries) {
      if (!b.contains(_n(e.brand))) continue;
      for (final k in e.keys) {
        final nk = _n(k);
        if (m == nk || (nk.length >= 4 && m.contains(nk))) {
          exact.add(e.spec);
          break;
        }
        if (nk.startsWith(m)) {
          prefix.add(e.spec);
          break;
        }
      }
    }
    return exact.isNotEmpty ? exact : prefix;
  }

  /// 依廠牌與型號查詢第一筆規格（向下相容）；查無則回傳 null。
  static VehicleSpec? lookup(String brand, String model) {
    final all = lookupAll(brand, model);
    return all.isEmpty ? null : all.first;
  }
}
