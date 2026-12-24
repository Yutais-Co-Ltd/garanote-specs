import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class FuelPriceBoard {
  final double cpc92;
  final double cpc95;
  final double cpc98;
  final double cpcDiesel;
  final double fpcc92;
  final double fpcc95;
  final double fpcc98;
  final double fpccDiesel;
  final String effectiveDate;
  final DateTime fetchedAt;
  final bool isFromCache;

  const FuelPriceBoard({
    required this.cpc92,
    required this.cpc95,
    required this.cpc98,
    required this.cpcDiesel,
    required this.fpcc92,
    required this.fpcc95,
    required this.fpcc98,
    required this.fpccDiesel,
    required this.effectiveDate,
    required this.fetchedAt,
    this.isFromCache = false,
  });

  Map<String, dynamic> toJson() => {
        'cpc92': cpc92,
        'cpc95': cpc95,
        'cpc98': cpc98,
        'cpcDiesel': cpcDiesel,
        'fpcc92': fpcc92,
        'fpcc95': fpcc95,
        'fpcc98': fpcc98,
        'fpccDiesel': fpccDiesel,
        'effectiveDate': effectiveDate,
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  factory FuelPriceBoard.fromJson(Map<String, dynamic> j,
      {bool isFromCache = true}) {
    double d(String k, double fallback) =>
        (j[k] is num) ? (j[k] as num).toDouble() : fallback;
    return FuelPriceBoard(
      cpc92: d('cpc92', 0),
      cpc95: d('cpc95', 0),
      cpc98: d('cpc98', 0),
      cpcDiesel: d('cpcDiesel', 0),
      fpcc92: d('fpcc92', 0),
      fpcc95: d('fpcc95', 0),
      fpcc98: d('fpcc98', 0),
      fpccDiesel: d('fpccDiesel', 0),
      effectiveDate: (j['effectiveDate'] as String?) ?? '',
      fetchedAt: DateTime.tryParse((j['fetchedAt'] as String?) ?? '') ??
          DateTime.now(),
      isFromCache: isFromCache,
    );
  }
}

/// 台灣中油（官方 OpenData）與台塑石化今日牌價抓取、本機快取與 Google Maps 加油站導航。
class FuelPriceService {
  static const _cacheKey = 'cached_fuel_price_board_v1';
  static const _cpcUrl =
      'https://vipmbr.cpc.com.tw/opendata/MainProdListPrice';
  static const _fpccUrl = 'https://www.fpcc.com.tw/tw/price';

  static String _formatRocDate(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 7) {
      final y = int.parse(digits.substring(0, 3)) + 1911;
      final m = digits.substring(3, 5);
      final d = digits.substring(5, 7);
      return '$y/$m/$d';
    }
    return raw;
  }

  /// 取得最新油價（優先使用 6 小時內本機快取；forceRefresh = true 時強制連網更新）。
  static Future<FuelPriceBoard?> fetchPrices({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    FuelPriceBoard? cached;
    final rawCache = prefs.getString(_cacheKey);
    if (rawCache != null && rawCache.isNotEmpty) {
      try {
        cached = FuelPriceBoard.fromJson(
          jsonDecode(rawCache) as Map<String, dynamic>,
          isFromCache: true,
        );
      } catch (_) {}
    }

    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.fetchedAt).inHours < 6) {
      return cached;
    }

    try {
      final res = await http
          .get(Uri.parse(_cpcUrl))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
        double p92 = 0, p95 = 0, p98 = 0, diesel = 0;
        String effDate = '';

        for (final item in list) {
          if (item is! Map<String, dynamic>) continue;
          final typeName = (item['型別名稱'] ?? '').toString();
          if (!typeName.contains('汽柴油零售')) continue;
          final name = (item['產品名稱'] ?? '').toString();
          final price =
              double.tryParse((item['參考牌價_金額'] ?? '').toString()) ?? 0;
          final dateStr = (item['牌價生效日期'] ?? '').toString();
          if (dateStr.isNotEmpty) effDate = _formatRocDate(dateStr);

          if (name.contains('92')) {
            p92 = price;
          } else if (name.contains('95')) {
            p95 = price;
          } else if (name.contains('98')) {
            p98 = price;
          } else if (name.contains('超級柴油')) {
            diesel = price;
          }
        }

        if (p95 > 0) {
          // 嘗試解析台塑官網牌價；若官網改版或連線逾時則以中油同級牌價作為參考基準
          double f92 = p92, f95 = p95, f98 = p98, fd = diesel;
          try {
            final fpRes = await http
                .get(Uri.parse(_fpccUrl))
                .timeout(const Duration(seconds: 5));
            if (fpRes.statusCode == 200) {
              final html = utf8.decode(fpRes.bodyBytes);
              double? extract(String label) {
                final m = RegExp('$label[^0-9]{0,80}([23][0-9]\\.[0-9])')
                    .firstMatch(html);
                return m != null ? double.tryParse(m.group(1)!) : null;
              }

              f92 = extract('92無鉛') ?? p92;
              f95 = extract('95\\+?無鉛') ?? p95;
              f98 = extract('98無鉛') ?? p98;
              fd = extract('超級柴油') ?? diesel;
            }
          } catch (_) {}

          final fresh = FuelPriceBoard(
            cpc92: p92,
            cpc95: p95,
            cpc98: p98,
            cpcDiesel: diesel,
            fpcc92: f92,
            fpcc95: f95,
            fpcc98: f98,
            fpccDiesel: fd,
            effectiveDate: effDate,
            fetchedAt: DateTime.now(),
            isFromCache: false,
          );
          await prefs.setString(_cacheKey, jsonEncode(fresh.toJson()));
          return fresh;
        }
      }
    } catch (_) {}

    return cached;
  }

  /// 開啟外部地圖應用程式搜尋附近加油站（可指定「中油」或「台塑」）。
  static Future<bool> openNearbyGasStations({String brand = ''}) async {
    final keyword = brand.isEmpty ? '加油站' : '$brand加油站';
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(keyword)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}