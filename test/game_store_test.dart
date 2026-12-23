import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/game/core/game_store.dart';
import 'package:nuqta_learning/game/core/levels.dart';
import 'package:nuqta_learning/game/core/session.dart';
import 'package:nuqta_learning/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<AnswerRecord> recs(int ok, int bad, int li) => [
      for (var i = 0; i < ok; i++) AnswerRecord('$li:0:$i', li, true),
      for (var i = 0; i < bad; i++) AnswerRecord('$li:1:$i', li, false),
    ];

void main() {
  test('جلسة درس كاملة تمنح نجومًا وتفتح الدرس التالي وتحسب السلسلة', () async {
    SharedPreferences.setMockInitialValues({});
    await ProgressStore.instance.load();
    final g = GameStore.instance;
    await g.load();
    var t = DateTime(2026, 11, 29, 10);
    g.now = () => t;

    final o = await g.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 0, records: recs(10, 0, 0), maxCombo: 10));
    expect(o.stars, 3);
    expect(g.isLessonUnlocked(1), isTrue);
    expect(g.isLessonUnlocked(2), isFalse);
    expect(o.streak, 1);
    expect(g.badges, contains('first'));

    t = DateTime(2026, 11, 30, 9);
    final o2 = await g.finishSession(SessionSummary(kind: SessionKind.lesson, lessonIndex: 1, records: recs(6, 4, 1), maxCombo: 3));
    expect(o2.streak, 2);
    expect(g.mistakes.length, 4);

    await g.finishSession(SessionSummary(kind: SessionKind.review, records: [AnswerRecord('1:1:0', 1, true)]));
    expect(g.mistakes.length, 3);
  });

  test('مستويات الخبرة', () {
    expect([0, 99, 100, 299, 300, 600].map(levelForXp).toList(), [1, 1, 2, 2, 3, 4]);
  });
}
