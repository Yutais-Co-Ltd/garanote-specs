/// 日期以 yyyy-MM-dd 字串存入 SQLite。
String dateToDb(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateFromDb(Object? s) => DateTime.tryParse('$s') ?? DateTime.now();

DateTime? dateFromDbOrNull(Object? s) =>
    s == null ? null : DateTime.tryParse('$s');

String formatDate(DateTime d) => dateToDb(d).replaceAll('-', '/');

double toDouble(Object? v) => (v as num?)?.toDouble() ?? 0;
int toInt(Object? v) => (v as num?)?.toInt() ?? 0;
