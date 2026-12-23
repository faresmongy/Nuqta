import 'package:flutter/foundation.dart';

import '../data/curriculum.dart';
import '../data/prefs_store.dart';
import '../game/core/levels.dart';
import '../game/core/model.dart' show normalizeDigits;

/// تقدم اللاعب في الدروس: نقاط الخبرة وأفضل نجوم لكل درس.
///
/// المفاتيح القديمة (`faris_xp` و`faris_stars`) باقية كما هي حتى تُحدَّث
/// النسخة المثبتة فوق القديمة دون فقدان تقدم أي لاعب.
class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  PrefsStore? _prefs;
  int xp = 0;
  List<int> bestStars = List<int>.filled(totalLessons, 0);
  int lessonsAttempted = 0;

  Future<void> load() async {
    final p = _prefs = await PrefsStore.open();
    bestStars = List<int>.filled(totalLessons, 0);
    xp = p.intOr('faris_xp', 0).clamp(0, 100000000).toInt();

    // ترحيل: أي قائمة نجوم محفوظة تُقرأ عنصرًا بعنصر. لو تغيّر عدد الدروس
    // في إصدار جديد نحتفظ بالقيم الموجودة ونكمل الباقي بأصفار، بدل إسقاط
    // تقدم اللاعب كله.
    final stored = p.listOr('faris_stars');
    for (var i = 0; i < totalLessons && i < stored.length; i++) {
      final value = int.tryParse(stored[i].trim());
      if (value != null && value >= 0 && value <= 3) bestStars[i] = value;
    }
    lessonsAttempted = bestStars.where((s) => s > 0).length;

    if (stored.isNotEmpty && stored.length != totalLessons) {
      await _writeStars();
    }
  }

  int starsForLesson(int index) {
    if (index < 0 || index >= bestStars.length) return 0;
    return bestStars[index];
  }

  bool isLessonCompleted(int index) => starsForLesson(index) >= 2;
  int get completedLessons => bestStars.where((s) => s >= 2).length;
  int get totalStars => bestStars.fold(0, (a, b) => a + b);
  double get progress => totalLessons == 0 ? 0 : completedLessons / totalLessons;

  /// المستوى من نفس الصيغة التي تعرضها الشاشات وتحسبها الشارات.
  int get level => levelForXp(xp);
  int get xpToNextLevel => xpForLevelStart(level + 1) - xp;

  /// يضيف نقاط خبرة من وضع لا يرتبط بدرس (تحدٍّ يومي، زعيم، سباق...).
  Future<void> addXp(int gained) async {
    if (gained <= 0) return;
    final oldXp = xp;
    xp = (xp + gained).clamp(0, 100000000).toInt();
    try {
      await _prefs?.setInt('faris_xp', xp);
      notifyListeners();
    } catch (_) {
      xp = oldXp;
      rethrow;
    }
  }

  Future<void> recordLesson({required int index, required int stars, required int gainedXp}) async {
    if (index < 0 || index >= totalLessons) return;
    final oldXp = xp;
    final oldStars = List<int>.from(bestStars);
    xp = (xp + gainedXp).clamp(0, 100000000).toInt();
    if (stars > bestStars[index]) bestStars[index] = stars.clamp(0, 3).toInt();
    lessonsAttempted = bestStars.where((s) => s > 0).length;
    try {
      await _prefs?.setInt('faris_xp', xp);
      await _writeStars();
      notifyListeners();
    } catch (_) {
      xp = oldXp;
      bestStars = oldStars;
      lessonsAttempted = bestStars.where((s) => s > 0).length;
      rethrow;
    }
  }

  /// يمسح التقدم المحفوظ ويعيد الحالة الافتراضية (طريق الخروج من بيانات تالفة).
  Future<void> reset() async {
    final p = _prefs ??= await PrefsStore.open();
    xp = 0;
    bestStars = List<int>.filled(totalLessons, 0);
    lessonsAttempted = 0;
    await p.setInt('faris_xp', 0);
    await _writeStars();
    notifyListeners();
  }

  Future<void> _writeStars() async {
    await _prefs?.setStringList('faris_stars', bestStars.map((v) => '$v').toList());
  }

  /// لقطة من الحالة تُستخدم للرجوع عنها لو فشل الحفظ في منتصف جلسة.
  ProgressSnapshot snapshot() => (xp: xp, stars: List<int>.from(bestStars), lessonsAttempted: lessonsAttempted);

  void restore(ProgressSnapshot s) {
    xp = s.xp;
    bestStars = List<int>.from(s.stars);
    lessonsAttempted = s.lessonsAttempted;
    notifyListeners();
  }
}

typedef ProgressSnapshot = ({int xp, List<int> stars, int lessonsAttempted});

int starsForScore(int correctOnFirstTry, int total) {
  if (total <= 0) return 0;
  final ratio = correctOnFirstTry / total;
  if (ratio >= .9) return 3;
  if (ratio >= .6) return 2;
  if (ratio >= .4) return 1;
  return 0;
}

/// توحيد الأرقام العربية والفارسية، من مكان واحد في طبقة النطاق.
String normalizeArabicDigits(String value) => normalizeDigits(value);
