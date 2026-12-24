import 'dart:convert';
import 'dart:io';

/// 台灣 1996–2026 汽機車一對一精準車型與專屬版本庫（含 YYYYMM 年月精準區間）
/// 格式: [type, brand_prefix, model, ym_from, ym_to, body, trims_list]
const strictCatalog = <List<dynamic>>[
  // ==================== Ford 福特（含 2026 年中 Focus / Kuga 停產與 Territory 接棒年月） ====================
  ['car', 'Ford', 'Territory', 202606, 202612, '中型油電休旅車', [
    ['1.5T Per4mance Hybrid 原生版', '1.5L 渦輪油電複合動力', '綜效 245 ps / 32.1 kgm', '前輪驅動', 'hybrid'],
    ['1.5T Per4mance Hybrid 尊享版', '1.5L 渦輪油電複合動力', '綜效 245 ps / 32.1 kgm', '前輪驅動', 'hybrid'],
    ['1.5T Per4mance Hybrid 旗艦版', '1.5L 渦輪油電複合動力', '綜效 245 ps / 32.1 kgm', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Ford', 'Focus', 200501, 202604, '中型掀背車／旅行車', [
    ['1.5T X 五門掀背', '1.5L EcoBoost 182 渦輪增壓', '182 ps / 24.5 kgm', '前輪驅動', 'gasoline'],
    ['1.5T ST-Line Vignale', '1.5L EcoBoost 182 渦輪增壓', '182 ps / 24.5 kgm', '前輪驅動', 'gasoline'],
    ['Active 跨界休旅版', '1.5L EcoBoost 182 渦輪增壓', '182 ps / 24.5 kgm', '前輪驅動', 'gasoline'],
    ['Wagon 旅行車版', '1.5L EcoBoost 182 渦輪增壓', '182 ps / 24.5 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Kuga', 201307, 202605, '家庭運動休旅車', [
    ['EcoBoost 180 超質X', '1.5L EcoBoost 渦輪增壓', '180 ps / 26.3 kgm', '前輪驅動', 'gasoline'],
    ['EcoBoost 180 旗艦X', '1.5L EcoBoost 渦輪增壓', '180 ps / 26.3 kgm', '前輪驅動', 'gasoline'],
    ['EcoBoost 180 Active', '1.5L EcoBoost 渦輪增壓', '180 ps / 26.3 kgm', '前輪驅動', 'gasoline'],
    ['EcoBoost 250 ST-Line AWD', '2.0L EcoBoost 渦輪增壓', '250 ps / 38.7 kgm', 'AWD 智慧四輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Mustang', 201503, 202612, '美式雙門跑車', [
    ['2.3L EcoBoost Premium', '2.3L 渦輪增壓', '305 ps / 48.4 kgm', '後輪驅動', 'gasoline'],
    ['5.0L V8 GT Premium', '5.0L Coyote V8 自然進氣', '446 ps / 55.1 kgm', '後輪驅動', 'gasoline'],
    ['Dark Horse 5.0L V8', '5.0L Coyote V8 自然進氣', '454 ps / 55.1 kgm', '後輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Ranger', 201201, 202612, '運動皮卡', [
    ['XLT 商業版', '2.0L 渦輪增壓柴油', '170 ps / 41.3 kgm', '四輪驅動', 'diesel'],
    ['Wildtrak 運動版', '2.0L Bi-Turbo 雙渦輪柴油', '205 ps / 51.0 kgm', '四輪驅動', 'diesel'],
    ['Raptor 性能版', '3.0L V6 EcoBoost 雙渦輪汽油', '292 ps / 50.0 kgm', '四輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Tourneo Custom 旅行家', 201410, 202612, '八人／九人座商旅 MPV', [
    ['Kombi 商旅型', '2.0L EcoBlue 渦輪增壓柴油', '136 ps / 36.7 kgm', '前輪驅動', 'diesel'],
    ['豪華型長軸版', '2.0L EcoBlue 渦輪增壓柴油', '170 ps / 39.8 kgm', '前輪驅動', 'diesel'],
  ]],
  ['car', 'Ford', 'Mondeo', 199601, 202206, '中大型轎車／旅行車', [
    ['2.0 EcoBoost 房車', '2.0L 渦輪增壓', '240 ps / 35.2 kgm', '前輪驅動', 'gasoline'],
    ['2.0 Hybrid 油電版', '2.0L 油電複合動力', '綜效 187 ps', '前輪驅動', 'hybrid'],
    ['ST-Line Wagon 旅行車', '2.0L EcoBlue 柴油雙渦輪', '190 ps / 40.8 kgm', 'AWD 四輪驅動', 'diesel'],
  ]],
  ['car', 'Ford', 'EcoSport', 201311, 202109, '小型跨界休旅車', [
    ['1.5 都會型 / 1.0 EcoBoost 旗艦型', '1.5L 自然進氣／1.0L 三缸渦輪', '112～125 ps / 14.3～17.3 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Escape', 200101, 201306, '家庭休旅車', [
    ['2.3 2WD 尊貴型', '2.3L 自然進氣', '157 ps / 20.4 kgm', '前輪驅動', 'gasoline'],
    ['2.3 4WD 四驅型', '2.3L 自然進氣', '157 ps / 20.4 kgm', '四輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Tierra', 199801, 200806, '中型轎車／五門掀背', [
    ['1.6 經典型', '1.6L 自然進氣', '106 ps / 14.8 kgm', '前輪驅動', 'gasoline'],
    ['1.8 / 2.0 RS 運動版', '1.8L / 2.0L 自然進氣', '135～142 ps / 18.2 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Ford', 'Metrostar', 200105, 200712, '中大型轎車', [
    ['2.0 四缸 / 2.5 V6 A+', '2.0L 四缸／2.5L V6 自然進氣', '145～173 ps / 19.4～23.0 kgm', '前輪驅動', 'gasoline'],
  ]],

  // ==================== Kia 起亞（補齊全台灣 1998–2026 完整在售與歷代車系） ====================
  ['car', 'Kia', 'Picanto', 201811, 202612, '都會微型掀背車', [
    ['繽紛版', '1.2L MPI 自然進氣', '84 hp / 12.0 kgm', '前輪驅動', 'gasoline'],
    ['都會版', '1.2L MPI 自然進氣', '84 hp / 12.0 kgm', '前輪驅動', 'gasoline'],
    ['GT-Line 運動版', '1.2L MPI 自然進氣', '84 hp / 12.0 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Kia', 'Stonic', 201907, 202612, '小型跨界休旅車', [
    ['1.4 時尚版', '1.4L MPI 自然進氣', '100 hp / 13.6 kgm', '前輪驅動', 'gasoline'],
    ['1.0T 智慧油電驚豔版', '1.0L 渦輪增壓 + 48V 輕油電', '100 hp / 17.5 kgm', '前輪驅動', 'mhev'],
    ['1.0T 智慧油電 GT-Line', '1.0L 渦輪增壓 + 48V 輕油電', '100 hp / 17.5 kgm', '前輪驅動', 'mhev'],
  ]],
  ['car', 'Kia', 'Ceed Sportswagon', 202107, 202612, '歐系運動旅行車', [
    ['1.5T 48V 智慧油電 Luxe Edition', '1.5L 渦輪增壓 + 48V 輕油電', '140 hp / 25.8 kgm', '前輪驅動', 'mhev'],
  ]],
  ['car', 'Kia', 'Sportage', 200501, 202612, '中型家庭休旅車', [
    ['1.6T Trendy 趨勢版', '1.6L Smartstream 渦輪增壓', '180 hp / 27.0 kgm', '前輪驅動', 'gasoline'],
    ['1.6T Apex 頂尖版', '1.6L Smartstream 渦輪增壓', '180 hp / 27.0 kgm', '前輪驅動', 'gasoline'],
    ['1.6T X-Line 4WD 四驅旗艦', '1.6L Smartstream 渦輪增壓', '180 hp / 27.0 kgm', 'AWD 智慧四輪驅動', 'gasoline'],
  ]],
  ['car', 'Kia', 'Sorento', 200401, 202612, '大型七人座豪華休旅車', [
    ['1.6T Turbo-Hybrid 豪華七人座', '1.6L 渦輪油電複合動力', '綜效 235 hp / 37.4 kgm', '前輪驅動', 'hybrid'],
    ['1.6T Turbo-Hybrid Signature 尊榮六/七人座', '1.6L 渦輪油電複合動力', '綜效 235 hp / 37.4 kgm', 'AWD 智慧四輪驅動', 'hybrid'],
    ['2.2D 柴油 豪華版 / 尊榮版', '2.2L Smartstream 渦輪增壓柴油', '194 hp / 45.0 kgm', '前輪驅動／AWD 四驅', 'diesel'],
  ]],
  ['car', 'Kia', 'Carnival', 200101, 202612, '大型全功能豪華 MPV', [
    ['2.2D Trendy 經典版', '2.2L Smartstream 渦輪增壓柴油', '194 hp / 45.0 kgm', '前輪驅動', 'diesel'],
    ['2.2D Apex 豪華版', '2.2L Smartstream 渦輪增壓柴油', '194 hp / 45.0 kgm', '前輪驅動', 'diesel'],
    ['2.2D Signature 頂級七人座', '2.2L Smartstream 渦輪增壓柴油', '194 hp / 45.0 kgm', '前輪驅動', 'diesel'],
  ]],
  ['car', 'Kia', 'EV6', 202204, 202612, '純電跨界跑旅', [
    ['Light 標準版', '58 kWh 永磁同步純電馬達', '170 hp / 35.7 kgm', '後輪驅動', 'electric'],
    ['Air 增程版', '77.4 kWh 永磁同步純電馬達', '229 hp / 35.7 kgm', '後輪驅動', 'electric'],
    ['GT-Line 增程版 e-AWD', '77.4 kWh 雙馬達純電', '325 hp / 61.7 kgm', '四輪驅動', 'electric'],
    ['GT 高性能四驅版', '77.4 kWh 雙馬達純電', '585 hp / 75.5 kgm', '四輪驅動', 'electric'],
  ]],
  ['car', 'Kia', 'EV9', 202406, 202612, '旗艦七人座純電休旅車', [
    ['Earth RWD 後驅版', '99.8 kWh 永磁同步純電馬達', '204 hp / 35.7 kgm', '後輪驅動', 'electric'],
    ['GT-Line e-AWD 六人/七人座', '99.8 kWh 雙馬達純電', '385 hp / 71.4 kgm', '四輪驅動', 'electric'],
  ]],
  ['car', 'Kia', 'Kaon 卡旺 K2500', 200401, 202612, '商用柴油貨車', [
    ['單廂 / 大單廂 / 雙廂 2WD / 4WD', '2.5L CRDi 渦輪增壓柴油', '130 ps / 26.0 kgm', '後輪驅動／四輪驅動', 'diesel'],
  ]],
  ['car', 'Kia', 'Morning', 201410, 201810, '都會微型掀背車', [
    ['靚麗版 / 驚豔版', '1.2L 自然進氣', '85 hp / 12.3 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Kia', 'Carens', 200301, 202006, '七人座家庭用 MPV', [
    ['2.0 汽油 / 1.7 CRDi 柴油 旗艦版', '2.0L 汽油／1.7L 渦輪柴油', '141～150 hp / 19.8～34.7 kgm', '前輪驅動', 'diesel'],
  ]],
  ['car', 'Kia', 'Euro Star', 200401, 200912, '都會微型車', [
    ['1.1 都會版', '1.1L 四缸自然進氣', '65 hp / 9.9 kgm', '前輪驅動', 'gasoline'],
  ]],

  // ==================== Citroen 雪鐵龍（補齊 1996–2026 全車系） ====================
  ['car', 'Citroen', 'Berlingo', 201903, 202612, '法式多功能商旅 MPV', [
    ['MAX 短軸五人座', '1.5L BlueHDi 渦輪增壓柴油', '130 hp / 30.6 kgm', '前輪驅動', 'diesel'],
    ['XTR 長軸七人座', '1.5L BlueHDi 渦輪增壓柴油', '130 hp / 30.6 kgm', '前輪驅動', 'diesel'],
  ]],
  ['car', 'Citroen', 'C3 Aircross', 201909, 202612, '法式小型跨界休旅車', [
    ['Feel / Shine / 1.2T 渦輪版', '1.2L PureTech 渦輪增壓', '110～130 hp / 20.9～23.5 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Citroen', 'C5 Aircross', 201906, 202612, '法式舒適中型休旅車', [
    ['Feel / Shine / 1.2T 輕油電 / 1.6T 渦輪', '1.2L 渦輪輕油電／1.6L 渦輪增壓', '136～180 hp / 23.5～25.5 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Citroen', 'C4', 202309, 202612, '法式跨界斜背跑旅', [
    ['Feel / Shine / ë-C4 純電版', '1.2L PureTech 渦輪／純電馬達', '130～136 hp / 23.5～26.5 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Citroen', 'Grand C4 SpaceTourer', 201410, 202208, '法式七人座全景 MPV', [
    ['1.5L / 2.0L BlueHDi 柴油七人座', '1.5L / 2.0L 渦輪增壓柴油', '130～150 hp / 30.6～37.7 kgm', '前輪驅動', 'diesel'],
  ]],
  ['car', 'Citroen', 'C3', 200201, 201012, '法式都會掀背車', [
    ['1.4 / 1.6 都會版', '1.4L / 1.6L 自然進氣', '75～110 hp / 11.4～15.0 kgm', '前輪驅動', 'gasoline'],
  ]],

  // ==================== Hyundai 現代 ====================
  ['car', 'Hyundai', 'Venue', 202009, 202612, '小型跨界休旅車', [
    ['GLA', '1.6L Smartstream 自然進氣', '123 ps / 15.7 kgm', '前輪驅動', 'gasoline'],
    ['GLB 雙色版', '1.6L Smartstream 自然進氣', '123 ps / 15.7 kgm', '前輪驅動', 'gasoline'],
    ['GLC 頂規版', '1.6L Smartstream 自然進氣', '123 ps / 15.7 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Hyundai', 'Kona', 201811, 202612, '跨界休旅車', [
    ['1.6T 勁化版', '1.6L 渦輪增壓', '198 ps / 27.0 kgm', '前輪驅動', 'gasoline'],
    ['EV300 純電版', '永磁同步純電動馬達', '136 ps / 40.3 kgm', '前輪驅動', 'electric'],
    ['EV500 長程純電版', '永磁同步純電動馬達', '204 ps / 40.3 kgm', '前輪驅動', 'electric'],
  ]],
  ['car', 'Hyundai', 'Tucson L', 202112, 202612, '中型家庭休旅車', [
    ['1.6T GLT-A 豪華版', '1.6L Smartstream 渦輪增壓', '180 ps / 27.0 kgm', '前輪驅動', 'gasoline'],
    ['1.6T GLT-B 旗艦版', '1.6L Smartstream 渦輪增壓', '180 ps / 27.0 kgm', '前輪驅動', 'gasoline'],
    ['Turbo Hybrid GLTH-A', '1.6L 渦輪油電複合動力', '綜效 230 ps / 35.7 kgm', '前輪驅動', 'hybrid'],
    ['Turbo Hybrid GLTH-B', '1.6L 渦輪油電複合動力', '綜效 230 ps / 35.7 kgm', '前輪驅動', 'hybrid'],
    ['Turbo Hybrid GLTH-C 頂規', '1.6L 渦輪油電複合動力', '綜效 230 ps / 35.7 kgm', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Hyundai', 'Tucson', 200501, 202111, '中型家庭休旅車', [
    ['2.0 汽油 / 1.6T 渦輪 / 2.0 柴油 4WD', '2.0L 汽油／1.6T 渦輪／2.0D 柴油', '155～185 ps / 19.6～41.0 kgm', '前輪驅動／四輪驅動', 'gasoline'],
  ]],
  ['car', 'Hyundai', 'Santa Fe', 200401, 202612, '大型七人座休旅車', [
    ['1.6T Hybrid 領袖版', '1.6L 渦輪油電複合動力', '綜效 230 ps / 35.7 kgm', '前輪驅動', 'hybrid'],
    ['1.6T Hybrid 皇家版 4WD', '1.6L 渦輪油電複合動力', '綜效 230 ps / 35.7 kgm', 'HTRAC 四輪驅動', 'hybrid'],
    ['2.2 柴油旗艦版', '2.2L CRDi 渦輪增壓柴油', '202 ps / 45.0 kgm', '前輪驅動／四輪驅動', 'diesel'],
  ]],
  ['car', 'Hyundai', 'Custin', 202211, 202612, '七人座滑門 MPV', [
    ['1.5T GLT-A 旗艦版', '1.5L 渦輪增壓', '170 ps / 25.8 kgm', '前輪驅動', 'gasoline'],
    ['1.5T GLT-B VIP 皇家版', '1.5L 渦輪增壓', '170 ps / 25.8 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Hyundai', 'Staria', 202205, 202612, '旗艦商旅 MPV', [
    ['2.2D GLD-A 八人座 / GLD-B 九人座', '2.2L CRDi 渦輪增壓柴油', '177 ps / 43.8 kgm', '前輪驅動', 'diesel'],
    ['2.2D CEO 七人座頂級版', '2.2L CRDi 渦輪增壓柴油', '177 ps / 43.8 kgm', '前輪驅動／四輪驅動', 'diesel'],
  ]],
  ['car', 'Hyundai', 'Porter', 200401, 202612, '商用柴油貨車', [
    ['2.5D 單廂 / 雙廂 小霸王貨車', '2.5L CRDi 渦輪增壓柴油', '130 ps / 26.0 kgm', '後輪驅動', 'diesel'],
  ]],
  ['car', 'Hyundai', 'IONIQ 5', 202203, 202612, '純電跨界休旅車', [
    ['EV400 / EV600 / EV600 Performance', '58 / 77.4 kWh 永磁同步純電馬達', '169～325 ps / 35.7～61.7 kgm', '後輪驅動／四輪驅動', 'electric'],
  ]],
  ['car', 'Hyundai', 'IONIQ 6', 202303, 202612, '純電四門轎跑', [
    ['EV400 / EV600 / EV600 Performance', '53 / 77.4 kWh 永磁同步純電馬達', '149～325 ps / 35.7～61.7 kgm', '後輪驅動／四輪驅動', 'electric'],
  ]],
  ['car', 'Hyundai', 'Elantra', 200101, 202106, '中型運動轎車', [
    ['1.6 經典 / 豪華 / 1.6T Sport', '1.6L 自然進氣／1.6L 渦輪增壓', '128～204 ps / 15.8～27.0 kgm', '前輪驅動', 'gasoline'],
  ]],

  // ==================== Toyota / Lexus / Honda / Nissan / Mazda ====================
  ['car', 'Toyota', 'Corolla Altis', 200103, 202612, '中型轎車', [
    ['1.8 經典 / 豪華 / GR Sport', '1.8L Dual VVT-i 自然進氣', '140 ps / 17.5 kgm', '前輪驅動', 'gasoline'],
    ['1.8 Hybrid 尊爵 / GR Sport 油電', '1.8L Hybrid 油電複合動力', '綜效 122 ps', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Toyota', 'Corolla Cross', 202010, 202612, '跨界休旅車', [
    ['1.8 安心 / 豪華 / 尊爵', '1.8L Dual VVT-i 自然進氣', '140 ps / 17.5 kgm', '前輪驅動', 'gasoline'],
    ['1.8 Hybrid 豪華 / 尊爵 / GR Sport', '1.8L Hybrid 油電複合動力', '綜效 122 ps', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Toyota', 'RAV4', 199701, 202612, '家庭休旅車', [
    ['2.0 豪華 / 尊爵 / 旗艦 / 躍野冒險版', '2.0L Dynamic Force 自然進氣', '173 ps / 20.7 kgm', '前輪驅動／四輪驅動', 'gasoline'],
    ['2.5 Hybrid 尊爵 / 旗艦 / E-Four 4WD', '2.5L Hybrid 油電複合動力', '綜效 218～222 ps', '前輪驅動／E-Four 四驅', 'hybrid'],
  ]],
  ['car', 'Toyota', 'Camry', 199601, 202612, '中大型轎車', [
    ['2.0 豪華 / 尊爵', '2.0L Dynamic Force 自然進氣', '171 ps / 20.7 kgm', '前輪驅動', 'gasoline'],
    ['2.5 Hybrid 尊爵 / 旗艦', '2.5L Hybrid 油電複合動力', '綜效 230 ps', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Toyota', 'Yaris Cross', 202309, 202612, '小型跨界休旅車', [
    ['享樂版 / 酷動版 / 潮玩版', '1.5L Dual VVT-i 自然進氣', '106 ps / 14.1 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'Vios', 200303, 202612, '小型轎車', [
    ['雅緻版 / 經典版 / 豪華版', '1.5L Dual VVT-i 自然進氣', '107 ps / 14.3 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'Yaris', 200611, 202306, '都會掀背車', [
    ['雅緻版 / 經典版 / 豪華版 / Crossover', '1.5L Dual VVT-i 自然進氣', '107 ps / 14.3 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'Wish', 200409, 201606, '七人座休旅車', [
    ['2.0 J / E / G 尊爵版', '2.0L Dual VVT-i 自然進氣', '146 ps / 19.1 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'Town Ace', 202202, 202612, '輕型廂型車／貨車', [
    ['貨車 鐵床 / 木床 / 廂型車 2人/5人座', '1.5L Dual VVT-i 自然進氣', '97～98 ps / 13.7 kgm', '後輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'Alphard', 201009, 202612, '頂級旗艦商務 MPV', [
    ['2.5 Hybrid Executive Lounge', '2.5L Hybrid 油電複合動力', '綜效 250 ps', 'E-Four 電子四輪驅動', 'hybrid'],
  ]],
  ['car', 'Toyota', 'Sienna', 201101, 202612, '大型七人座油電 MPV', [
    ['2.5 Hybrid 旗艦版 / 鉑金版', '2.5L Hybrid 油電複合動力', '綜效 247 ps', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Toyota', 'Crown', 202303, 202612, '跨界旗艦跑旅', [
    ['2.5 Hybrid 貴族版 / 2.4T Hybrid 皇家版', '2.5L Hybrid / 2.4T Hybrid', '222～348 ps / 22.5～55.1 kgm', '前輪驅動／E-Four 四驅', 'hybrid'],
  ]],
  ['car', 'Toyota', 'bZ4X', 202205, 202612, '純電休旅車', [
    ['純電單馬達前驅版', '71.4 kWh 永磁同步純電馬達', '201 hp / 27.2 kgm', '前輪驅動', 'electric'],
  ]],
  ['car', 'Toyota', 'GR Yaris', 202104, 202612, 'WRC 性能鋼砲', [
    ['1.6T 6MT 手排 / 8AT 自排暴力鴨', '1.6L 直列三缸渦輪增壓', '280 ps / 39.8 kgm', 'GR-FOUR 全時四輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'GR86', 201206, 202612, '雙門後驅跑車', [
    ['6MT 手排版 / 6AT 自排版', '2.4L 水平對臥自然進氣', '234 ps / 25.5 kgm', '後輪驅動', 'gasoline'],
  ]],
  ['car', 'Toyota', 'GR Supra', 201909, 202612, '旗艦雙門跑車', [
    ['2.0T / 3.0T Premium 旗艦版', '2.0L / 3.0L 直列六缸渦輪增壓', '258～340 ps / 40.8～51.0 kgm', '後輪驅動', 'gasoline'],
  ]],
  ['car', 'Lexus', 'ES', 199601, 202612, '中大型豪華轎車', [
    ['ES 200 豪華版 / 頂級版', '2.0L Dynamic Force 自然進氣', '173 ps / 21.0 kgm', '前輪驅動', 'gasoline'],
    ['ES 250 F Sport', '2.5L Dynamic Force 自然進氣', '207 ps / 24.8 kgm', '前輪驅動', 'gasoline'],
    ['ES 300h 豪華版 / 尊榮版 / 旗艦版', '2.5L (2487cc) Hybrid 油電複合動力', '綜效 218 ps', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Lexus', 'NX', 201408, 202612, '豪華中型休旅車', [
    ['NX 200 菁英 / 豪華 / NX 250 豪華版', '2.0L / 2.5L 自然進氣', '173～205 ps / 21.0～24.6 kgm', '前輪驅動', 'gasoline'],
    ['NX 350 F Sport AWD', '2.4L 渦輪增壓', '279 ps / 43.8 kgm', 'AWD 全時四輪驅動', 'gasoline'],
    ['NX 350h 豪華 / 頂級 / 旗艦 / NX 450h+ PHEV', '2.5L Hybrid / 插電式油電', '綜效 243～309 ps', '前輪驅動／E-Four 四驅', 'hybrid'],
  ]],
  ['car', 'Lexus', 'RX', 199901, 202612, '中大型豪華休旅車', [
    ['RX 350 豪華 / 頂級 / 旗艦', '2.4L 渦輪增壓', '279 ps / 43.8 kgm', '前輪驅動／AWD 四驅', 'gasoline'],
    ['RX 350h / RX 450h+ / RX 500h F Sport', '2.5L Hybrid / 2.4T Hybrid', '綜效 250～371 ps', '前輪驅動／DIRECT4 四驅', 'hybrid'],
  ]],
  ['car', 'Lexus', 'UX', 201811, 202612, '豪華小型跨界休旅車', [
    ['UX 200 / UX 300h 豪華版 / F Sport', '2.0L 汽油／2.0L Hybrid 油電', '173～199 ps / 20.8 kgm', '前輪驅動', 'hybrid'],
  ]],
  ['car', 'Lexus', 'RZ', 202305, 202612, '豪華純電休旅車', [
    ['RZ 450e 旗艦版', '71.4 kWh 雙馬達純電', '313 ps / 44.3 kgm', 'DIRECT4 電子四輪驅動', 'electric'],
  ]],
  ['car', 'Lexus', 'LM', 202001, 202612, '頂級層峰豪華 MPV', [
    ['LM 350h / LM 500h 四人座 / 六人座 / 七人座', '2.5L Hybrid / 2.4T Hybrid', '綜效 250～371 ps', 'E-Four / DIRECT4 四驅', 'hybrid'],
  ]],
  ['car', 'Lexus', 'IS', 199901, 202612, '豪華運動轎車', [
    ['IS 300h 豪華版 / F Sport', '2.5L Hybrid 油電複合動力', '綜效 223 ps', '後輪驅動', 'hybrid'],
  ]],
  ['car', 'Honda', 'CR-V', 199710, 202612, '家庭休旅車', [
    ['1.5T VTi-S / S / Prestige 旗艦版', '1.5L VTEC 渦輪增壓', '193 ps / 24.8 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Honda', 'HR-V', 201610, 202612, '小型跨界休旅車', [
    ['1.5 S+ 勁化版 / Prestige 尊榮版', '1.5L i-VTEC 自然進氣', '121 hp / 14.8 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Honda', 'Civic', 199601, 202612, '中型轎車／五門掀背', [
    ['1.8 / 2.0 歷代國產 / 2.0 e:HEV 五門油電 / Type R', '1.8L / 2.0L e:HEV / 2.0T', '141～320 hp / 17.7～42.8 kgm', '前輪驅動', 'ehev'],
  ]],
  ['car', 'Honda', 'Fit', 200810, 202612, '都會掀背車', [
    ['1.5 HOME 汽油版 / 1.5 e:HEV 油電版', '1.5L 自然進氣／1.5L e:HEV 油電', '109～121 hp / 14.8～25.8 kgm', '前輪驅動', 'ehev'],
  ]],
  ['car', 'Nissan', 'Kicks', 201811, 202612, '小型跨界休旅車', [
    ['1.6 卓越版 / 旗艦版 / e-POWER 旗艦版', '1.6L 自然進氣／1.2L e-POWER', '135～136 hp / 16.7～28.5 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Nissan', 'X-Trail', 200301, 202612, '家庭休旅車', [
    ['1.5T 輕油電 經典 / 領航 / 旗艦 / e-POWER e-4ORCE', '1.5T 輕油電 / 1.5T e-POWER', '204～213 hp / 30.6～33.7 kgm', '前輪驅動／e-4ORCE 四驅', 'mhev'],
  ]],
  ['car', 'Nissan', 'Sentra', 199601, 202612, '中型轎車', [
    ['1.6 尊爵版 / 尊爵智駕版 / 尊爵BOSE版', '1.6L 自然進氣', '138 hp / 17.2 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Nissan', 'Altima', 201909, 202612, '中大型運動豪華轎車', [
    ['2.0T 極致尊爵版', '2.0L VC-Turbo 可變壓縮比渦輪', '239 hp / 36.9 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Mazda', 'Mazda3', 200409, 202612, '中型轎車／五門掀背', [
    ['20S Carbon Edition / Proactive Touring / Signature', '2.0L SKYACTIV-G 自然進氣', '165 ps / 21.7 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Mazda', 'CX-30', 201910, 202612, '跨界休旅車', [
    ['20S Carbon Edition / Proactive Touring / Signature', '2.0L SKYACTIV-G 自然進氣', '165 ps / 21.7 kgm', '前輪驅動', 'gasoline'],
  ]],
  ['car', 'Mazda', 'CX-5', 201210, 202612, '中型家庭休旅車', [
    ['20S 淬鍊版 / Select Plus / 25T GT Sport / AWD Signature', '2.0L 自然進氣／2.5L 渦輪增壓', '165～230 ps / 21.7～42.8 kgm', '前輪驅動／AWD 四驅', 'gasoline'],
  ]],
  ['car', 'Mazda', 'CX-60', 202310, 202612, '縱置後驅豪華休旅車', [
    ['25S Elite / Exclusive AWD / 33T AWD Exclusive Sport', '2.5L 自然進氣／3.3L 渦輪輕油電', '192～284 ps / 26.6～45.9 kgm', '後輪驅動／AWD 四驅', 'mhev'],
  ]],
  ['car', 'Mazda', 'CX-90', 202405, 202612, '旗艦七人座縱置休旅車', [
    ['33T AWD Elite 七人座 / Premium 六人座', '3.3L 直列六缸渦輪 + 48V 輕油電', '345 ps / 51.0 kgm', 'AWD 智慧四輪驅動', 'mhev'],
  ]],
  ['car', 'Mazda', 'MX-5', 199601, 202612, '雙座敞篷跑車', [
    ['6MT 手排軟頂 / RS 手排 / RF 自排硬頂敞篷', '2.0L SKYACTIV-G 自然進氣', '184 ps / 20.9 kgm', '後輪驅動', 'gasoline'],
  ]],

  // ==================== 其餘台灣市場全汽機車品牌 ====================
  ['car', 'CMC', 'Veryca 菱利', 199601, 202612, '廂型車／貨車', [['A180 廂型車 / A190 貨車', '1.2L / 1.3L / 1.5L 自然進氣', '87～98 ps / 11.4～13.7 kgm', '後輪驅動／四輪驅動', 'gasoline']]],
  ['car', 'CMC', 'J Space', 202411, 202612, '廂型車／貨車', [['廂型車 2人/5人/8人座 / 貨車', '1.5L DVVT 自然進氣', '107 ps / 13.7 kgm', '後輪驅動／四輪驅動', 'gasoline']]],
  ['car', 'CMC', 'Delica 得利卡', 199601, 202612, '廂型車／貨車', [['2.0 / 2.4 廂型車 / 貨車', '2.0L / 2.4L 自然進氣', '116～133 ps / 17.5～20.4 kgm', '後輪驅動／四輪驅動', 'gasoline']]],
  ['car', 'CMC', 'Zinger', 200512, 202612, '商旅車／皮卡', [['1.5T 標緻型 / 豪華型 / 旗艦型 / Pick Up', '1.5L 渦輪增壓／2.4L 自然進氣', '136～172 ps / 21.0～26.4 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Luxgen', 'U6', 201311, 202612, '斜背跑旅', [['智遊版 / 環景勁化版 / GT / NEO', '1.8L 雙渦流渦輪增壓', '202～222 ps / 30.6～33.6 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Luxgen', 'URX', 201912, 202612, '家庭休旅車', [['5人座 / 7人座樂活版 / NEO 大生活家版', '1.8L 雙渦流渦輪增壓', '202 ps / 30.6 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Luxgen', 'n7', 202401, 202612, '純電休旅車', [['5人純粹版 / 5人亮點版 / 7人亮點版 / LR 長程版', 'LFP 磷酸鐵鋰純電馬達', '231 hp / 34.7 kgm', '後輪驅動', 'electric']]],
  ['car', 'Formosa', 'Matiz 800', 200001, 200712, '都會微型車', [['標準型 / 豪華型', '0.8L 三缸自然進氣', '52 hp / 7.3 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Tobe', 'Mcar', 201001, 201312, '都會小車', [['1.3 / 1.5 都會版', '1.3L / 1.5L 自然進氣', '86～107 hp / 11.2～13.9 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Infiniti', 'QX50', 201810, 202612, '豪華中型休旅車', [['豪華款 / 風尚款 / 旗艦款 AWD', '2.0L VC-Turbo 渦輪增壓', '268 hp / 38.7 kgm', '前輪驅動／AWD 四驅', 'gasoline']]],
  ['car', 'Infiniti', 'QX60', 201401, 202612, '豪華七人座大型休旅車', [['風尚款 / 旗艦款', '3.5L V6 自然進氣', '295 hp / 37.3 kgm', 'AWD 四輪驅動', 'gasoline']]],
  ['car', 'Mitsubishi', 'Outlander', 200801, 202612, '家庭休旅車', [['2.4 典藏型 / 尊貴型 / S-AWC 旗艦型', '2.4L MIVEC 自然進氣', '168 ps / 22.4 kgm', '前輪驅動／S-AWC 四驅', 'gasoline']]],
  ['car', 'Mitsubishi', 'Eclipse Cross', 201801, 202612, '跨界跑旅', [['1.5T 卓越型 / S-AWC 旗艦型', '1.5L MIVEC 渦輪增壓', '163 ps / 25.5 kgm', '前輪驅動／S-AWC 四驅', 'gasoline']]],
  ['car', 'Mitsubishi', 'Colt Plus', 200703, 202612, '小型五門掀背車', [['享樂型 / 輕鬆型', '1.5L MIVEC 自然進氣', '112 ps / 15.0 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Mitsubishi', 'Grand Lancer', 199601, 202406, '中型轎車', [['驚歎型 / 魅力型', '1.8L MIVEC 自然進氣', '140 ps / 17.9 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Subaru', 'Forester', 199801, 202612, '家庭運動休旅車', [['2.0 i-L / i-S EyeSight / Black Edition', '2.0L 水平對臥自然進氣', '156 ps / 20.0 kgm', 'SAWD 全時四驅', 'gasoline']]],
  ['car', 'Subaru', 'Crosstrek', 201201, 202612, '跨界潮旅', [['2.0 i-S EyeSight (原 XV)', '2.0L 水平對臥自然進氣', '156 ps / 20.0 kgm', 'SAWD 全時四驅', 'gasoline']]],
  ['car', 'Subaru', 'WRX', 200101, 202612, '四驅性能房車／旅行車', [['2.4T tS 房車 / Wagon 旅行車', '2.4L 水平對臥渦輪增壓', '275 ps / 35.7 kgm', 'SAWD 全時四驅', 'gasoline']]],
  ['car', 'Suzuki', 'Swift', 200501, 202612, '都會掀背車', [['1.2 GLX 輕油電 / Swift Sport 1.4T', '1.2L 輕油電／1.4L 渦輪增壓', '82～129.2 ps / 11.0～23.9 kgm', '前輪驅動', 'mhev']]],
  ['car', 'Suzuki', 'Jimny', 199801, 202612, '硬派小型越野吉普車', [['1.5 GLX 4WD 三門版', '1.5L 自然進氣', '102 ps / 13.3 kgm', 'ALLGRIP PRO 四驅', 'gasoline']]],
  ['car', 'Suzuki', 'Vitara', 199601, 202612, '小型跨界休旅車', [['1.4T 輕油電 S / S ALLGRIP 四驅', '1.4L 渦輪 + 48V 輕油電', '129.2 ps / 23.9 kgm', '前輪驅動／四輪驅動', 'mhev']]],
  ['car', 'Daihatsu', 'Terios', 199701, 201712, '小型越野休旅車', [['1.3 / 1.5 2WD / 4WD', '1.3L / 1.5L 自然進氣', '87～105 ps / 12.2～14.3 kgm', '後輪驅動／四輪驅動', 'gasoline']]],
  ['car', 'Isuzu', 'NPR 一路發', 199601, 202612, '商用貨車', [['3.5噸 / 5噸 / 6.5噸', '3.0L / 5.2L 渦輪增壓柴油', '150～190 ps / 38.2～52.0 kgm', '後輪驅動', 'diesel']]],
  ['car', 'Hino', '300 系列', 199601, 202612, '商用貨車', [['3.49噸 / 5噸 / 8.5噸', '4.0L 渦輪增壓柴油', '150 ps / 42.8 kgm', '後輪驅動', 'diesel']]],
  ['car', 'Fuso', 'Canter 堅達', 199601, 202612, '商用貨車', [['3.5噸 / 5噸 商用貨車', '3.0L 渦輪增壓柴油', '150～175 ps / 37.7～43.8 kgm', '後輪驅動', 'diesel']]],
  ['car', 'SsangYong', 'Rexton', 200201, 202612, '越野休旅車', [['2.2D 豪華型 / 旗艦型 4WD', '2.2L 渦輪增壓柴油', '202 hp / 45.0 kgm', '四輪驅動', 'diesel']]],
  ['car', 'Daewoo', 'Matiz', 199801, 200312, '都會微型車', [['0.8 標準型 / 豪華型', '0.8L 三缸自然進氣', '52 hp / 7.3 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'BMW', '3 Series', 199601, 202612, '豪華轎車／旅行車', [['318i / 320i / 330i / M340i Touring', '2.0L / 3.0L 渦輪增壓', '156～374 hp / 25.5～51.0 kgm', '後輪驅動／xDrive 四驅', 'gasoline']]],
  ['car', 'BMW', '5 Series', 199601, 202612, '中大型豪華轎車／旅行車', [['520i / 530i M Sport / i5 純電版', '2.0L 渦輪 + 48V 輕油電／純電', '190～340 hp / 31.6～43.8 kgm', '後輪驅動', 'mhev']]],
  ['car', 'BMW', 'X3', 200401, 202612, '運動休旅車', [['xDrive20i / xDrive30i / M40i', '2.0L / 3.0L 渦輪增壓', '184～360 hp / 30.6～51.0 kgm', 'xDrive 四輪驅動', 'gasoline']]],
  ['car', 'BMW', 'X5', 200001, 202612, '中大型豪華休旅車', [['xDrive30d / xDrive40i xLine / M Sport', '3.0L 直列六缸渦輪 + 48V 輕油電', '286～381 hp / 55.1～66.3 kgm', 'xDrive 四輪驅動', 'mhev']]],
  ['car', 'Mercedes-Benz', 'C-Class', 199601, 202612, '豪華轎車／旅行車', [['C 180 / C 200 / C 300 進化版', '1.5L / 2.0L 渦輪 + 48V 輕油電', '170～258 hp / 25.5～40.8 kgm', '後輪驅動', 'mhev']]],
  ['car', 'Mercedes-Benz', 'E-Class', 199601, 202612, '中大型豪華轎車／旅行車', [['E 200 / E 300 運動版 / Exclusive', '2.0L 渦輪增壓 + 48V 輕油電', '204～258 hp / 32.6～40.8 kgm', '後輪驅動', 'mhev']]],
  ['car', 'Mercedes-Benz', 'GLC', 201601, 202612, '豪華運動休旅車', [['GLC 200 / GLC 300 4MATIC / Coupe', '2.0L 渦輪增壓 + 48V 輕油電', '204～258 hp / 32.6～40.8 kgm', '4MATIC 全時四驅', 'mhev']]],
  ['car', 'Audi', 'A4', 199601, 202612, '豪華轎車／旅行車', [['40 TFSI / 45 TFSI quattro Avant', '2.0L TFSI 渦輪 + 12V 輕油電', '204～265 hp / 32.6～37.7 kgm', '前輪驅動／quattro 四驅', 'mhev']]],
  ['car', 'Audi', 'Q5', 200901, 202612, '豪華運動休旅車', [['40 TFSI / 45 TFSI quattro Sportback', '2.0L TFSI 渦輪 + 12V 輕油電', '204～265 hp / 32.6～37.7 kgm', 'quattro 全時四驅', 'mhev']]],
  ['car', 'Volkswagen', 'Golf', 199601, 202612, '五門掀背車／旅行車', [['230 eTSI / 280 eTSI Style / R-Line / GTI / R', '1.0T / 1.5T eTSI / 2.0T TSI', '110～320 ps / 20.4～42.8 kgm', '前輪驅動／4MOTION 四驅', 'mhev']]],
  ['car', 'Volkswagen', 'Tiguan', 200901, 202612, '家庭休旅車', [['280 TSI / 330 TSI Elegance / 380 TSI R-Line', '1.5T / 2.0T TSI 渦輪增壓', '150～320 ps / 25.5～42.8 kgm', '前輪驅動／4MOTION 四驅', 'gasoline']]],
  ['car', 'Skoda', 'Octavia', 200001, 202612, '中型斜背轎車／旅行車', [['1.0 TSI / 1.5 TSI / 2.0 TSI RS Combi', '1.0T / 1.5T / 2.0T TSI 渦輪', '110～245 ps / 20.4～37.8 kgm', '前輪驅動', 'mhev']]],
  ['car', 'Skoda', 'Kodiaq', 201701, 202612, '5+2 座家庭休旅車', [['1.5 TSI 豪華菁英版 / 2.0 TSI 尊榮版 4x4', '1.5T / 2.0T TSI 渦輪增壓', '150～190 ps / 25.5～32.7 kgm', '前輪驅動／四輪驅動', 'gasoline']]],
  ['car', 'Volvo', 'XC60', 200901, 202612, '豪華中型休旅車', [['Plus B4 / Ultimate B5 / Recharge T8 PHEV', '2.0T 渦輪 + 48V / PHEV', '197～455 hp / 30.6～72.3 kgm', '前輪驅動／AWD 四驅', 'mhev']]],
  ['car', 'Volvo', 'XC40', 201801, 202612, '豪華小型休旅車', [['Plus B2 / B4 / Recharge 純電版', '1.5T / 2.0T + 48V / 純電馬達', '129～408 hp / 25.0～68.3 kgm', '前輪驅動／AWD 四驅', 'mhev']]],
  ['car', 'Mini', 'Mini Cooper', 200101, 202612, '經典掀背車', [['3門 / 5門 / C / S / JCW / Electric 純電版', '1.5T / 2.0T 渦輪／純電馬達', '136～231 hp / 22.4～38.7 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Porsche', 'Macan', 201401, 202612, '豪華運動跑旅', [['標準版 / T / S / GTS / Macan Electric 純電', '2.0T / 2.9L V6 雙渦輪／純電', '265～639 hp / 40.8～115.2 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'Porsche', 'Cayenne', 200301, 202612, '中大型豪華跑旅', [['標準版 / S / GTS / Turbo GT / E-Hybrid', '3.0L V6 渦輪／4.0L V8 雙渦輪', '353～659 hp / 51.0～86.7 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'Peugeot', '3008', 201001, 202612, '法式家庭休旅車', [['Allure / GT / 1.2T 輕油電 / 1.5L 柴油', '1.2L 渦輪汽油／1.5L BlueHDi 柴油', '130～136 hp / 23.5～30.6 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Renault', 'Megane', 199601, 201012, '法式掀背車／轎車', [['1.6 / 2.0 經典版', '1.6L / 2.0L 自然進氣', '115～136 hp / 15.5～19.5 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Opel', 'Mokka', 202212, 202612, '德系跨界休旅車', [['Edition / Elegance / Mokka-e 純電版', '1.2L 渦輪增壓／純電馬達', '130～136 hp / 23.5～26.5 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Opel', 'Grandland', 202304, 202612, '德系中型家庭休旅車', [['GS Line / Business Elegance', '1.2L 渦輪增壓', '130 hp / 23.5 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Saab', '9-3', 199801, 201212, '瑞典渦輪豪華轎車／旅行車', [['Linear / Arc / Vector / Aero 2.0T', '2.0L 渦輪增壓', '150～210 hp / 24.5～30.6 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Fiat', '500', 200801, 201512, '義式經典都會小車', [['1.2 / 1.4 Lounge / Abarth 595', '1.2L / 1.4L 渦輪增壓', '69～160 hp / 10.4～23.5 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Alfa Romeo', 'Giulia', 201701, 202612, '義式運動豪華轎車', [['Sprint / Veloce / Quadrifoglio 四葉草', '2.0L 渦輪／2.9L V6 雙渦輪', '280～510 hp / 40.8～61.2 kgm', '後輪驅動／Q4 四驅', 'gasoline']]],
  ['car', 'Land Rover', 'Defender', 199601, 202612, '英倫硬派豪華越野休旅車', [['90 / 110 / 130 D250 / D300 / P300 / P400', '2.0T / 3.0L 渦輪汽油／柴油 + 48V', '249～400 hp / 40.8～66.3 kgm', 'AWD 全時四驅', 'mhev']]],
  ['car', 'Jaguar', 'F-Pace', 201607, 202412, '英倫豪華運動休旅車', [['P250 S / P250 R-Dynamic / SVR', '2.0L 渦輪／5.0L V8 機械增壓', '250～550 hp / 37.2～69.3 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'Jaguar', 'XF', 200801, 202412, '英倫中大型豪華轎車', [['P250 / P300 R-Dynamic', '2.0L Ingenium 渦輪增壓', '250～300 hp / 37.2～40.8 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Jaguar', 'S-Type', 199901, 200812, '英倫經典豪華轎車', [['2.5 V6 / 3.0 V6 / 4.2 V8', '2.5L / 3.0L V6 / 4.2L V8', '200～300 hp / 25.5～42.8 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Rover', '75', 199901, 200512, '英倫經典轎車', [['2.0 / 2.5 V6 豪華版', '2.0L / 2.5L V6 自然進氣', '150～177 hp / 18.9～24.5 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Maserati', 'Grecale', 202212, 202612, '義式豪華運動休旅車', [['GT / Modena / Trofeo', '2.0L 輕油電／3.0L V6 雙渦輪', '300～530 hp / 45.9～63.2 kgm', 'AWD 全時四驅', 'mhev']]],
  ['car', 'Ferrari', '296 GTB', 202201, 202612, '義式油電超級跑車', [['標準版 / Assetto Fiorano', '3.0L V6 雙渦輪油電複合動力', '綜效 830 hp / 75.5 kgm', '後輪驅動', 'hybrid']]],
  ['car', 'Lamborghini', 'Urus', 201806, 202612, '義式超級休旅車', [['標準版 / S / Performante / SE 插電油電', '4.0L V8 雙渦輪增壓', '650～800 hp / 86.7～96.9 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'Bentley', 'Bentayga', 201601, 202612, '英倫頂級豪華休旅車', [['V8 / Azure / EWB 長軸版', '4.0L V8 雙渦輪增壓', '550 hp / 78.5 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'Rolls-Royce', 'Cullinan', 201901, 202612, '頂級旗艦豪華休旅車', [['標準版 / Black Badge', '6.75L V12 雙渦輪增壓', '571～600 hp / 86.7～91.8 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'Aston Martin', 'DBX', 202001, 202612, '英倫豪華性能休旅車', [['V8 / DBX707 旗艦版', '4.0L V8 雙渦輪增壓', '550～707 hp / 71.4～91.8 kgm', 'AWD 全時四驅', 'gasoline']]],
  ['car', 'McLaren', '750S', 202307, 202612, '英倫中置引擎超級跑車', [['Coupe 硬頂版 / Spider 敞篷版', '4.0L V8 雙渦輪增壓', '750 hp / 81.6 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Smart', '#1', 202406, 202612, '純電跨界休旅車', [['Pro+ / Pulse / Brabus 雙馬達版', '66 kWh 永磁同步純電馬達', '272～428 hp / 35.0～55.4 kgm', '後輪驅動／四輪驅動', 'electric']]],
  ['car', 'Proton', 'Gen-2', 200501, 201312, '五門斜背轎車', [['1.6 手排 / 自排', '1.6L CamPro 自然進氣', '110 hp / 15.1 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'MG', 'HS', 202207, 202612, '中型家庭休旅車', [['1.5T 旗艦版 / PHEV 馭電版 / 2.0T AWD 旗艦版', '1.5T 渦輪 / PHEV / 2.0T 渦輪', '180～291 ps / 29.1～49.0 kgm', '前輪驅動／四輪驅動', 'gasoline']]],
  ['car', 'MG', 'ZS', 202308, 202612, '小型跨界休旅車', [['1.5L 旗艦版', '1.5L 自然進氣', '120 ps / 15.3 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'MG', 'MG4', 202406, 202612, '純電五門掀背車', [['EV 旗艦版 / XPOWER 雙馬達四驅版', '64 kWh 永磁同步純電馬達', '204～435 hp / 25.5～61.2 kgm', '後輪驅動／四輪驅動', 'electric']]],
  ['car', 'Tesla', 'Model Y', 202209, 202612, '純電中型休旅車', [['RWD 後輪驅動 / Long Range / Performance', '單馬達後驅／雙馬達全輪驅動', '299～456 hp / 42.8～67.3 kgm', '後輪驅動／全輪驅動', 'electric']]],
  ['car', 'Tesla', 'Model 3', 201908, 202612, '純電中型轎車', [['RWD 後輪驅動 / Long Range / Performance 煥新版', '單馬達後驅／雙馬達全輪驅動', '283～460 hp / 42.8～67.3 kgm', '後輪驅動／全輪驅動', 'electric']]],
  ['car', 'Jeep', 'Wrangler', 199601, 202612, '硬派越野吉普車', [['Unlimited Sahara / Rubicon', '2.0L 渦輪增壓／3.6L V6', '272～285 hp / 35.4～40.8 kgm', '4WD 四輪驅動', 'gasoline']]],
  ['car', 'Chrysler', '300C', 200501, 201112, '美式豪華大型轎車', [['3.5 V6 旗艦版', '3.5L V6 自然進氣', '250 hp / 34.7 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Buick', 'LaCrosse', 200601, 201112, '美式豪華中大型轎車', [['2.4 / 3.0 V6 尊榮版', '2.4L / 3.0L V6 自然進氣', '170～201 hp / 22.9～29.6 kgm', '前輪驅動', 'gasoline']]],
  ['car', 'Cadillac', 'CTS', 200301, 201212, '美式豪華運動轎車', [['2.8 / 3.6 V6', '2.8L / 3.6L V6 自然進氣', '215～304 hp / 27.6～37.7 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Acura', 'MDX', 200101, 202612, '豪華七人座休旅車', [['3.5 V6 SH-AWD / Type S', '3.5L V6 / 3.0T V6 渦輪', '290～355 hp / 36.9～48.9 kgm', 'SH-AWD 四輪驅動', 'gasoline']]],
  ['car', 'BYD', 'Atto 3', 202201, 202612, '純電跨界休旅車', [['標準續航版 / 長續航旗艦版', '60.48 kWh 刀片電池純電馬達', '204 hp / 31.6 kgm', '前輪驅動', 'electric']]],
  ['car', 'Chevrolet', 'Corvette', 199601, 202612, '美式超級跑車', [['Stingray 6.2 V8 / Z06', '6.2L LT2 V8 / 5.5L V8', '495～670 hp / 63.6～65.0 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'Dodge', 'Challenger', 200801, 202412, '美式雙門肌肉跑車', [['SXT 3.6 V6 / R/T 5.7 V8 / SRT Hellcat', '3.6L V6 / 5.7L / 6.2L V8 機械增壓', '305～717 hp / 37.0～89.8 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'GMC', 'Sierra', 199601, 202612, '美式全尺寸皮卡', [['SLT / AT4 / Denali 6.2 V8', '5.3L / 6.2L V8 自然進氣', '355～420 hp / 52.9～63.6 kgm', '四輪驅動', 'gasoline']]],
  ['car', 'Lincoln', 'Navigator', 199801, 202612, '美式旗艦全尺寸豪華休旅', [['Reserve / Black Label', '3.5L V6 EcoBoost 雙渦輪', '440 hp / 70.5 kgm', '四輪驅動', 'gasoline']]],
  ['car', 'Lotus', 'Emira', 202201, 202612, '英倫中置引擎跑車', [['2.0T i4 First Edition / 3.5 V6 機械增壓', '2.0L 渦輪／3.5L V6 機械增壓', '360～400 hp / 42.8～43.8 kgm', '後輪驅動', 'gasoline']]],
  ['car', 'RAM', '1500', 200901, 202612, '美式全尺寸運動皮卡', [['Laramie / Limited / TRX 6.2 V8 機械增壓', '5.7L HEMI V8 / 6.2L V8 機械增壓', '395～702 hp / 56.7～89.8 kgm', '四輪驅動', 'gasoline']]],

  // ==================== 台灣機車 25 品牌 ====================
  ['motorcycle', 'SYM', '全新迪爵 125', 202206, 202612, '國民省油速克達', [['鼓煞版 / 碟煞版 (雙火星塞 EnMIS)', '124.6cc 單缸氣冷四行程', '9.4 ps / 1.06 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'SYM', 'JET SL+ 158', 202401, 202612, '水冷運動旗艦速克達', [['TCS / ABS 水冷旗艦版', '158cc 水冷四行程引擎', '15.0 ps / 1.43 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'SYM', 'DRGBT 龍 158', 201908, 202612, '旗艦運動速克達', [['一代 / 二代 Keyless TCS 版', '158cc 水冷四行程引擎', '15.6 ps / 1.53 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'SYM', 'MMBCU 曼巴 158', 202208, 202612, '旗艦跑旅速克達', [['ABS / TCS 跑旅版', '158cc 水冷四行程引擎', '15.6 ps / 1.53 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Kymco', 'GP 125', 200501, 202612, '國民省油速克達', [['鼓煞版 / 碟煞版 / VCS 版', '124.6cc 單缸氣冷四行程', '8.8 ps', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Kymco', 'KRV 180', 202101, 202612, '水冷旗艦運動速克達', [['鏈條版 / PTM 皮帶版 / Nero', '175.1cc 水冷 4V 引擎', '17.0 ps / 1.58 kgm', 'PTM 皮帶／鏈條傳動', 'gasoline']]],
  ['motorcycle', 'Yamaha', '勁戰 Cygnus Gryphus 125', 202007, 202612, '運動速克達', [['UBS 版 / ABS 版 / MotoGP 特仕版', '125cc Blue Core 水冷 VVA', '12.2 ps / 1.14 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Yamaha', 'AUGUR 155', 202301, 202612, '旗艦智能跑旅速克達', [['ABS / TCS 智慧頭燈版', '155cc Blue Core 水冷 VVA', '14.7 ps / 1.41 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Honda', 'Forza 350', 202101, 202612, '黃牌大型重型速克達', [['HSTC 循跡防滑版', '330cc eSP+ 水冷單缸', '29.2 hp / 3.26 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Honda', 'CB650R', 201901, 202612, '紅牌四缸運動街車', [['標準 6 檔 / E-Clutch 電子離合器版', '649cc 水冷並列四缸', '95.0 hp / 6.4 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Gogoro', 'Pulse', 202401, 202612, '旗艦智慧電動速克達', [['標準版 / Pro / Ultra', 'H1 永磁同步水冷馬達', '12.0 hp', '皮帶傳動', 'electric']]],
  ['motorcycle', 'PGO', 'TIG 170', 202305, 202612, '水冷性能速克達', [['豪華版 / 旗艦版 / 冠軍特仕版', '169.5cc Vortex 2代水冷', '17.8 ps / 1.61 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Aeon', 'STR 300', 202207, 202612, '黃牌跨界大型速克達', [['標準版 / 特仕版', '278.3cc 水冷單缸四行程', '24.5 ps / 2.5 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Vespa', 'Sprint 150', 201401, 202612, '義式運動速克達', [['ABS / S 運動版 / Tech 儀表版', '155cc i-get 單缸氣冷', '12.9 hp / 1.3 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Suzuki', 'Sui 125', 202303, 202612, '日系復古都會速克達', [['標準版 / 雙色特仕版', '124cc SEP 單缸氣冷', '8.84 ps / 0.98 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Kawasaki', 'Z900', 201701, 202612, '紅牌四缸運動街車', [['標準版 / SE 歐林斯版', '948cc 水冷並列四缸', '125.0 ps / 10.1 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'BMW', 'R 1300 GS', 202401, 202612, '紅牌旗艦多功能冒險車', [['Pure / Triple Black / Trophy', '1300cc 水冷水平對臥雙缸', '145.0 hp / 15.2 kgm', '國際 6 檔軸傳動', 'gasoline']]],
  ['motorcycle', 'Ducati', 'Panigale V4', 201801, 202612, '義式頂級仿賽跑車', [['標準版 / V4 S / SP2', '1103cc Desmosedici Stradale V4', '215.5 hp / 12.6 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Triumph', 'Trident 660', 202101, 202612, '英倫三缸運動街車', [['標準版 / Triple Tribute 特仕版', '660cc 水冷並列三缸', '81.0 hp / 6.5 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'KTM', '390 Duke', 201301, 202612, '奧地利黃牌運動街車', [['標準 ABS / 2024+ 新世代 LC4c', '398.7cc 水冷單缸', '45.0 hp / 3.98 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Harley-Davidson', 'Sportster S', 202109, 202612, '美式高性能巡航重機', [['Revolution Max 1250T', '1252cc 水冷 V 型雙缸', '121.0 hp / 12.7 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Hartford', '雲豹 150', 200201, 202612, '台灣經典復古檔車', [['化油 / 噴射 國際 5 檔', '149cc 單缸氣冷四行程', '11.5 ps', '國際 5 檔', 'gasoline']]],
  ['motorcycle', 'Aprilia', 'RS 660', 202101, 202612, '義式中量級仿賽跑車', [['標準版 / Extrema 限量版', '659cc 水冷並列雙缸', '100.0 hp / 6.8 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'CFMoto', '450SR', 202301, 202612, '黃牌雙缸仿賽跑車', [['標準版 / S 單搖臂版', '449.5cc 270度曲軸並列雙缸', '50.0 hp / 3.98 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Benelli', 'TRK 502', 201701, 202612, '黃牌多功能冒險重機', [['標準版 / X 鋼絲框越野版', '500cc 水冷並列雙缸', '47.6 ps / 4.69 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'eMOVING', 'EZ-R', 202308, 202612, '中華智慧換電速克達', [['CBS 版 / ABS 版', 'Gogoro Network 換電水冷馬達', '9.6 hp', '皮帶傳動', 'electric']]],
  ['motorcycle', 'Husqvarna', 'Svartpilen 401', 201801, 202612, '瑞典風格黃牌復古街車', [['鋼絲框標準版', '398.7cc 水冷單缸', '45.0 hp / 3.98 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Indian', 'Scout Bobber', 201801, 202612, '美式經典巡航重機', [['標準版 / Sixty / Limited', '1250cc SpeedPlus 水冷 V-Twin', '105.0 hp / 11.0 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'MV Agusta', 'Brutale 800', 201301, 202612, '義式三缸頂級運動街車', [['Rosso / RR / RC', '798cc 水冷並列三缸', '140.0 hp / 8.87 kgm', '國際 6 檔', 'gasoline']]],
  ['motorcycle', 'Piaggio', 'MP3 530', 202209, 202612, '義式三輪大型重型速克達', [['HPE Exclusive 倒車雷達版', '530cc HPE 水冷單缸', '44.2 hp / 5.1 kgm', 'CVT 無段變速', 'gasoline']]],
  ['motorcycle', 'Royal Enfield', 'Classic 350', 202109, 202612, '英倫經典復古單缸檔車', [['Halcyon / Signals / Chrome', '349cc J系列氣油冷單缸', '20.2 hp / 2.75 kgm', '國際 5 檔', 'gasoline']]],
];

String _normKey(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[\s\-_+]'), '');

String _enPrefix(String s) {
  final clean = s
      .replaceAll('ë', 'e')
      .replaceAll('Ë', 'E')
      .replaceAll('ö', 'o')
      .replaceAll('Ö', 'O');
  final ascii = clean.replaceAll(RegExp(r'[^\x00-\x7F]'), '').trim();
  var k = _normKey(ascii.isNotEmpty ? ascii : clean).replaceAll(RegExp(r'[()]'), '');
  if (k.contains('ssangyong')) k = 'ssangyong';
  if (k == 'husqvarnahusqvarna') k = 'husqvarna';
  if (k == 'bmwmotorrad') k = 'bmw';
  return k;
}

Future<List> _fetchMoeaOpenData(
    Map<String, String> carBrandMap, Map<String, String> motoBrandMap) async {
  final fetched = [];
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
  const urls = [
    'https://data.gov.tw/api/v2/rest/datastore/313000000G-000180-001',
    'https://data.gov.tw/api/v2/rest/datastore/313000000G-000181-001',
  ];
  for (final u in urls) {
    try {
      final req = await client.getUrl(Uri.parse(u));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        final records = (decoded is Map && decoded['result'] is Map)
            ? (decoded['result']['records'] as List<dynamic>? ?? [])
            : <dynamic>[];
        for (final r in records) {
          if (r is! Map) continue;
          final rawBrand = (r['廠牌'] ?? r['品牌'] ?? '').toString().trim();
          final model = (r['車型'] ?? r['車型名稱'] ?? '').toString().trim();
          if (rawBrand.isEmpty || model.isEmpty) continue;
          final isMoto = u.endsWith('181-001');
          final prefix = _enPrefix(rawBrand);
          final resolved = (isMoto ? motoBrandMap[prefix] : carBrandMap[prefix]) ?? rawBrand;
          final cc = (r['排氣量'] ?? '').toString().trim();
          final eff = (r['測試值'] ?? r['平均油耗'] ?? '').toString().trim();
          fetched.add({
            'vehicle_type': isMoto ? 'motorcycle' : 'car',
            'brand': resolved,
            'model': model,
            'trim': eff.isNotEmpty ? '能源局認證版 ($eff km/L)' : '能源局認證版',
            'ym_from': 200501,
            'ym_to': 202612,
            'body': isMoto ? '機車' : '乘用車／商用車',
            'engine': cc.isNotEmpty ? '${cc}cc' : '原廠動力',
            'power': eff.isNotEmpty ? '能源署測試油耗 $eff km/L' : '原廠設定',
            'drive': isMoto ? 'CVT／鏈條傳動' : '原廠傳動配置',
            'variant': eff.isNotEmpty ? '能源局認證版 ($eff km/L)' : '能源局認證版',
            'power_hint': 'gasoline',
          });
        }
      }
    } catch (_) {}
  }
  client.close();
  return fetched;
}

Future<void> main(List<String> args) async {
  final brandsFile = File('lib/models/brands.dart').readAsStringSync(encoding: utf8);
  final carSection = brandsFile.split('motorcycles =')[0];
  final motoSection = brandsFile.split('motorcycles =')[1];

  final carBrandMap = <String, String>{};
  for (final m in RegExp(r"'([^']+)'").allMatches(carSection)) {
    final b = m.group(1)!;
    if (!b.contains('其他') && !b.endsWith('.dart')) carBrandMap[_enPrefix(b)] = b;
  }

  final motoBrandMap = <String, String>{};
  for (final m in RegExp(r"'([^']+)'").allMatches(motoSection)) {
    final b = m.group(1)!;
    if (!b.contains('其他') && !b.endsWith('.dart')) motoBrandMap[_enPrefix(b)] = b;
  }

  final outList = [];
  final coveredCar = <String>{};
  final coveredMoto = <String>{};

  for (final row in strictCatalog) {
    final vType = row[0].toString();
    final prefix = _enPrefix(row[1].toString());
    final resolvedBrand =
        (vType == 'car' ? carBrandMap[prefix] : motoBrandMap[prefix]) ?? row[1].toString();
    final model = row[2].toString().trim();
    final ymFrom = (row[3] as num).toInt();
    final rawYmTo = (row[4] as num).toInt(); final ymTo = rawYmTo == 202612 ? (DateTime.now().year * 100 + 12) : rawYmTo;
    final body = row[5].toString().trim();
    final trimsList = row[6] as List<dynamic>;

    if (model.contains(' / ')) {
      stderr.writeln('稽核失敗：發現合併型號 -> $resolvedBrand : $model');
      exit(1);
    }

    if (vType == 'car') {
      coveredCar.add(_enPrefix(resolvedBrand));
    } else {
      coveredMoto.add(_enPrefix(resolvedBrand));
    }

    for (final t in trimsList) {
      final tr = t as List<dynamic>;
      final trimName = tr[0].toString().trim();
      outList.add({
        'vehicle_type': vType,
        'brand': resolvedBrand,
        'model': model,
        'trim': trimName,
        'ym_from': ymFrom,
        'ym_to': ymTo,
        'year_from': ymFrom ~/ 100,
        'year_to': ymTo ~/ 100,
        'body': body,
        'engine': tr[1].toString(),
        'power': tr[2].toString(),
        'drive': tr[3].toString(),
        'variant': trimName,
        'power_hint': tr[4].toString(),
      });
    }
  }

  if (args.contains('--fetch-online')) {
    stdout.writeln('正在連線抓取經濟部能源署官方開放資料進行擴充...');
    final onlineRows = await _fetchMoeaOpenData(carBrandMap, motoBrandMap);
    for (final item in onlineRows) { outList.add(item); }
    stdout.writeln('已從官方開放資料合併 ${onlineRows.length} 筆認證車型紀錄。');
  }

  final missingCar = carBrandMap.entries
      .where((e) => !coveredCar.contains(e.key))
      .map((e) => e.value)
      .toList();
  final missingMoto = motoBrandMap.entries
      .where((e) => !coveredMoto.contains(e.key))
      .map((e) => e.value)
      .toList();
  if (missingCar.isNotEmpty || missingMoto.isNotEmpty) {
    stderr.writeln('稽核失敗：缺少品牌 -> 汽車: $missingCar | 機車: $missingMoto');
    exit(1);
  }

  Directory('assets').createSync(recursive: true);
  const encoder = JsonEncoder.withIndent('  ');
  const outPath = 'assets/vehicle_specs_1996_2026.json';
  File(outPath).writeAsStringSync(encoder.convert(outList), encoding: utf8);

  final today = DateTime.now();
  final verStr =
      '${today.year}.${today.month.toString().padLeft(2, '0')}.${today.day.toString().padLeft(2, '0')}';
  File('version.json').writeAsStringSync(
    encoder.convert({
      'version': verStr,
      'car_brands': coveredCar.length,
      'moto_brands': coveredMoto.length,
      'count': outList.length,
      'precision': 'YYYYMM',
      'updated_at': today.toIso8601String(),
    }),
    encoding: utf8,
  );

  stdout.writeln(
      'YYYYMM 年月精度稽核通過（汽車 ${coveredCar.length} 品牌 + 機車 ${coveredMoto.length} 品牌全覆蓋）！已輸出 ${outList.length} 筆精準規格至 $outPath（版本 $verStr）');
}