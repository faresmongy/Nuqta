import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/curriculum.dart';

class ProgressStore extends ChangeNotifier {
  ProgressStore._();
  static final ProgressStore instance = ProgressStore._();

  SharedPreferences? _prefs;
  int xp = 0;
  List<int> bestStars = List<int>.filled(totalLessons, 0);
  int lessonsAttempted = 0;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    bestStars = List<int>.filled(totalLessons, 0);
    xp = (_prefs!.getInt('faris_xp') ?? 0).clamp(0, 100000000).toInt();
    final stored = _prefs!.getStringList('faris_stars');
    if (stored != null && stored.length == totalLessons) {
      final parsed = stored.map(int.tryParse).toList();
      if (parsed.every((v) => v != null && v >= 0 && v <= 3)) {
        bestStars = parsed.cast<int>();
      }
    }
    lessonsAttempted = bestStars.where((s) => s > 0).length;
  }

  int starsForLesson(int index) => bestStars[index];
  bool isLessonCompleted(int index) => bestStars[index] >= 2;
  int get completedLessons => bestStars.where((s) => s >= 2).length;
  int get totalStars => bestStars.fold(0, (a, b) => a + b);
  double get progress => totalLessons == 0 ? 0 : completedLessons / totalLessons;
  int get level => xp ~/ 100 + 1;
  int get xpToNextLevel => 100 - (xp % 100);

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
      await _prefs?.setStringList('faris_stars', bestStars.map((v) => '$v').toList());
      notifyListeners();
    } catch (_) {
      xp = oldXp;
      bestStars = oldStars;
      lessonsAttempted = bestStars.where((s) => s > 0).length;
      rethrow;
    }
  }
}

int starsForScore(int correctOnFirstTry, int total) {
  if (total <= 0) return 0;
  final ratio = correctOnFirstTry / total;
  if (ratio >= .9) return 3;
  if (ratio >= .6) return 2;
  if (ratio >= .4) return 1;
  return 0;
}

String normalizeArabicDigits(String value) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
  var result = value;
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(arabicIndic[i], '$i');
    result = result.replaceAll(easternArabicIndic[i], '$i');
  }
  return result;
}
