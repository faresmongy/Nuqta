import 'package:shared_preferences/shared_preferences.dart';

/// طبقة البيانات: كل قراءة وكتابة في التخزين المحلي تمر من هنا.
///
/// الشاشات لا تعرف شيئًا عن مفاتيح التخزين ولا عن [SharedPreferences]؛
/// المتجران ([ProgressStore] و[GameStore]) يقرآن ويكتبان عبر هذا الغلاف.
/// القراءة متسامحة: قيمة محفوظة بنوع مختلف أو نص تالف لا تُسقط التطبيق،
/// بل ترجع القيمة الافتراضية.
class PrefsStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsStore> open() async => PrefsStore(await SharedPreferences.getInstance());

  /// هل التخزين جاهز للقراءة والكتابة؟
  bool get isReady => true;

  int intOr(String key, int fallback) {
    final v = _prefs.get(key);
    if (v is int) return v;
    if (v is double) return v.isFinite ? v.toInt() : fallback;
    if (v is String) return int.tryParse(v.trim()) ?? fallback;
    if (v is bool) return v ? 1 : 0;
    return fallback;
  }

  bool boolOr(String key, bool fallback) {
    final v = _prefs.get(key);
    if (v is bool) return v;
    if (v is int) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      if (s == 'true' || s == '1') return true;
      if (s == 'false' || s == '0') return false;
    }
    return fallback;
  }

  String stringOr(String key, String fallback) {
    final v = _prefs.get(key);
    if (v is String) return v;
    if (v is num || v is bool) return '$v';
    return fallback;
  }

  /// قائمة نصوص، مع تحويل أي عنصر إلى نص بدل رفض القائمة كلها.
  List<String> listOr(String key) {
    final v = _prefs.get(key);
    if (v is List) return v.map((e) => '$e').toList();
    if (v is String && v.isNotEmpty) return [v];
    return const <String>[];
  }

  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  Future<void> setStringList(String key, List<String> value) => _prefs.setStringList(key, value);
}
