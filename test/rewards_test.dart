import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/game/core/game_store.dart';
import 'package:nuqta_learning/game/core/levels.dart';
import 'package:nuqta_learning/game/core/session.dart';
import 'package:nuqta_learning/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<AnswerRecord> records(int correct, int wrong, int lesson) => [
      for (var i = 0; i < correct; i++) AnswerRecord('$lesson:0:$i', lesson, true),
      for (var i = 0; i < wrong; i++) AnswerRecord('$lesson:1:$i', lesson, false),
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<GameStore> fresh({DateTime? at}) async {
    SharedPreferences.setMockInitialValues({});
    await ProgressStore.instance.load();
    final store = GameStore.instance;
    await store.load();
    store.now = () => at ?? DateTime(2026, 12, 23, 10);
    return store;
  }

  group('مكافآت جلسة الدرس', () {
    test('جلسة كاملة بلا أخطاء تمنح 3 نجوم وخبرة وجواهر وشارات', () async {
      final store = await fresh();
      final outcome = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(10, 0, 0), maxCombo: 10));

      expect(outcome.stars, 3);
      // 10 إجابات × 10 + مكافأة السلسلة 20 + إتمام 20 + 3 نجوم 15 = 155
      expect(outcome.xp, 155);
      expect(store.xp, 155);
      expect(store.gems, greaterThan(0));
      expect(outcome.firstClear, isTrue);
      expect(store.badges, containsAll(['first', 'star1', 'perfect1']));
      expect(store.isLessonUnlocked(1), isTrue);
      expect(store.isLessonUnlocked(2), isFalse);
    });

    test('إعادة درس بثلاث نجوم تعطي نصف الخبرة وثلث الجواهر', () async {
      final store = await fresh();
      await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(10, 0, 0), maxCombo: 10));
      final before = store.xp;
      final repeat = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(10, 0, 0), maxCombo: 10));

      expect(repeat.xp, 155 ~/ 2);
      expect(repeat.firstClear, isFalse);
      expect(store.xp, before + 155 ~/ 2);
      expect(store.progress.starsForLesson(0), 3);
    });

    test('نجمتان عند 60% ونجمة عند 40% وصفر تحت ذلك', () async {
      final store = await fresh();
      final two = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(6, 4, 0)));
      expect(two.stars, 2);
      final one = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 1, records: records(4, 6, 1)));
      expect(one.stars, 1);
      final none = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 2, records: records(3, 7, 2)));
      expect(none.stars, 0);
    });

    test('الخسارة بصفر نجوم لا تفتح الدرس التالي', () async {
      final store = await fresh();
      await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(1, 4, 0), won: false));
      expect(store.progress.starsForLesson(0), 0);
      expect(store.isLessonUnlocked(1), isFalse);
    });
  });

  group('السلسلة والزعماء والتحدي والسباق', () {
    test('السلسلة تزيد في اليوم التالي وتُصفَّر بعد يومين', () async {
      var day = DateTime(2026, 12, 21, 10);
      final store = await fresh(at: day);
      expect((await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(5, 0, 0)))).streak, 1);
      day = DateTime(2026, 12, 22, 10);
      store.now = () => day;
      expect((await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 1, records: records(5, 0, 1)))).streak, 2);
      day = DateTime(2026, 12, 25, 10);
      store.now = () => day;
      final afterGap = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 2, records: records(5, 0, 2)));
      expect(afterGap.streak, 1);
      expect(store.bestStreak, 2);
    });

    test('أول هزيمة لزعيم تفتح المكافأة الكبيرة مرة واحدة', () async {
      final store = await fresh();
      final first = await store.finishSession(SessionSummary(kind: SessionKind.boss, unitIndex: 0, records: records(12, 0, 0)));
      expect(first.firstClear, isTrue);
      expect(store.bossesDefeated, contains(0));
      final second = await store.finishSession(SessionSummary(kind: SessionKind.boss, unitIndex: 0, records: records(12, 0, 0)));
      expect(second.firstClear, isFalse);
    });

    test('التحدي اليومي مرة واحدة كل يوم', () async {
      final store = await fresh();
      final first = await store.finishSession(SessionSummary(kind: SessionKind.daily, records: records(5, 0, 0)));
      expect(store.dailyCount, 1);
      final second = await store.finishSession(SessionSummary(kind: SessionKind.daily, records: records(5, 0, 0)));
      expect(store.dailyCount, 1);
      expect(second.xp, lessThan(first.xp));
      expect(store.dailyDoneToday, isTrue);
    });

    test('سباق الدقيقة يسجّل الرقم القياسي ويمنح شارة', () async {
      final store = await fresh();
      final outcome = await store.finishSession(SessionSummary(kind: SessionKind.arcade, records: records(12, 2, 0), arcadeScore: 12));
      expect(outcome.newArcadeRecord, isTrue);
      expect(store.arcadeBest, 12);
      expect(store.badges, contains('speed10'));
      expect(outcome.xp, 48);
    });

    test('معمل الأخطاء يمسح الخطأ بعد إجابته صحيحة', () async {
      final store = await fresh();
      await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(0, 3, 0)));
      expect(store.mistakes.length, 3);
      await store.finishSession(SessionSummary(kind: SessionKind.review, records: [AnswerRecord(store.mistakes.first, 0, true)]));
      expect(store.mistakes.length, 2);
      expect(store.mistakesCleared, 1);
    });
  });

  group('المستويات', () {
    test('صيغة المستوى الواحدة', () {
      expect([0, 99, 100, 299, 300, 600].map(levelForXp).toList(), [1, 1, 2, 2, 3, 4]);
      expect(xpForLevelStart(1), 0);
      expect(xpForLevelStart(3), 300);
      expect(xpSpanForLevel(2), 200);
    });

    test('الارتقاء يظهر في نتيجة الجلسة وفي المتجرين', () async {
      final store = await fresh();
      await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: records(10, 0, 0), maxCombo: 10));
      expect(store.xp, 155);
      expect(store.level, levelForXp(155));
      expect(ProgressStore.instance.level, levelForXp(155));
      expect(store.xpIntoLevel, 55);
      expect(store.xpSpan, xpSpanForLevel(store.level));
      final outcome = await store.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 1, records: records(10, 0, 1), maxCombo: 10));
      expect(outcome.leveledUp, store.level > 2);
    });

    test('كل الدروس مربوطة بمنهج من 16 درسًا', () {
      expect(totalLessons, 16);
    });
  });
}
