import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/game/core/game_store.dart';
import 'package:nuqta_learning/game/core/session.dart';
import 'package:nuqta_learning/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> loadWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    await ProgressStore.instance.load();
    await GameStore.instance.load();
    GameStore.instance.now = () => DateTime(2026, 12, 23, 10);
  }

  test('التقدم يظل محفوظًا بعد إعادة التشغيل', () async {
    await loadWith({});
    await GameStore.instance.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 3, records: [
      for (var i = 0; i < 10; i++) AnswerRecord('3:0:$i', 3, true),
    ]));

    final xp = ProgressStore.instance.xp;
    final gems = GameStore.instance.gems;
    final streak = GameStore.instance.streak;

    // إعادة تشغيل: نقرأ من نفس التخزين المحفوظ دون تصفيره.
    final prefs = await SharedPreferences.getInstance();
    await ProgressStore.instance.load();
    await GameStore.instance.load();
    expect(prefs.getInt('faris_xp'), xp);
    expect(ProgressStore.instance.starsForLesson(3), 3);
    expect(GameStore.instance.gems, gems);
    expect(GameStore.instance.streak, streak);
  });

  test('قائمة نجوم أقصر من عدد الدروس تُرحَّل بدل أن تُمسح', () async {
    await loadWith({'faris_stars': ['3', '2', '1']});
    expect(ProgressStore.instance.starsForLesson(0), 3);
    expect(ProgressStore.instance.starsForLesson(1), 2);
    expect(ProgressStore.instance.starsForLesson(2), 1);
    expect(ProgressStore.instance.starsForLesson(3), 0);
    expect(ProgressStore.instance.bestStars.length, totalLessons);
  });

  test('قائمة نجوم أطول من عدد الدروس تُقصّ وتُحفظ بالطول الصحيح', () async {
    await loadWith({'faris_stars': [...List<String>.filled(totalLessons + 4, '2')]});
    expect(ProgressStore.instance.totalStars, totalLessons * 2);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('faris_stars')!.length, totalLessons);
  });

  test('مهارات ومحاولات محفوظة بطول مختلف تُرحَّل لا تُسقط', () async {
    await loadWith({'g_mastery': ['0.500', '1.000'], 'g_attempts': ['4', '2']});
    expect(GameStore.instance.mastery.length, totalLessons);
    expect(GameStore.instance.mastery[0], 0.5);
    expect(GameStore.instance.attempts[1], 2);
  });

  test('قيم محفوظة بنوع خاطئ لا تُسقط التطبيق', () async {
    await loadWith({
      'faris_xp': 'مش رقم',
      'faris_stars': 'تالف',
      'g_gems': 'خمسة',
      'g_onboarded': 'نعم',
      'g_mistakes': 42,
      'g_mastery': 'تالف',
      'g_boss': 'تالف',
    });
    expect(ProgressStore.instance.xp, 0);
    expect(ProgressStore.instance.totalStars, 0);
    expect(GameStore.instance.gems, 0);
    expect(GameStore.instance.onboarded, isFalse);
    expect(GameStore.instance.mistakes, isEmpty);
    expect(GameStore.instance.mastery.length, totalLessons);
  });

  test('إعادة الضبط تعيد الحالة الافتراضية وتحفظها', () async {
    await loadWith({'faris_xp': 500, 'faris_stars': List<String>.filled(totalLessons, '3'), 'g_gems': 90});
    await ProgressStore.instance.reset();
    await GameStore.instance.reset();
    expect(ProgressStore.instance.xp, 0);
    expect(ProgressStore.instance.totalStars, 0);
    expect(GameStore.instance.gems, 0);
    await ProgressStore.instance.load();
    await GameStore.instance.load();
    expect(ProgressStore.instance.xp, 0);
    expect(GameStore.instance.gems, 0);
  });
}
