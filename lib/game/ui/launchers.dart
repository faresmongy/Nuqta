import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/curriculum.dart';
import '../core/game_store.dart';
import '../core/model.dart';
import '../core/question_bank.dart';
import 'fx.dart';
import 'lesson_intro.dart';
import 'practice_screen.dart';

int unitOfLesson(int li) {
  var o = 0;
  for (var u = 0; u < curriculum.length; u++) {
    o += curriculum[u].lessons.length;
    if (li < o) return u;
  }
  return curriculum.length - 1;
}

PracticeConfig lessonConfig(int li) {
  final u = unitOfLesson(li);
  return PracticeConfig(
    kind: SessionKind.lesson,
    title: allLessons[li].title,
    lessonIndex: li,
    unitIndex: u,
    questions: QuestionBank.lessonSession(li, Random()),
    lives: 5,
    accent: GC.world(u),
    again: () => lessonConfig(li),
  );
}

Widget lessonPracticeScreen(int li) => PracticeScreen(config: lessonConfig(li));

PracticeConfig bossConfig(int unit) => PracticeConfig(
      kind: SessionKind.boss,
      title: 'زعيم ${curriculum[unit].title}',
      unitIndex: unit,
      questions: QuestionBank.bossSession(unit, Random()),
      lives: 3,
      accent: GC.world(unit),
      boss: true,
      again: () => bossConfig(unit),
    );

PracticeConfig dailyConfig() {
  final store = GameStore.instance;
  final played = store.playedLessons;
  return PracticeConfig(
    kind: SessionKind.daily,
    title: 'تحدّي اليوم',
    questions: QuestionBank.dailySession(store.now(), played.isEmpty ? [0] : played),
    accent: GC.orange,
  );
}

PracticeConfig reviewConfig() {
  final store = GameStore.instance;
  final specs = store.mistakes.take(10).toList();
  return PracticeConfig(
    kind: SessionKind.review,
    title: 'معمل الأخطاء',
    questions: QuestionBank.reviewSession(specs),
    accent: GC.red,
  );
}

PracticeConfig weakConfig() {
  final store = GameStore.instance;
  final weak = store.weakestLessons;
  final r = Random();
  final lessons = weak.isEmpty ? [0] : weak;
  final qs = <GameQuestion>[];
  final seen = <String>{};
  var guard = 0;
  while (qs.length < 10 && guard < 100) {
    guard++;
    final q = QuestionBank.randomGenerated(lessons[r.nextInt(lessons.length)], r);
    if (seen.add(q.prompt)) qs.add(q);
  }
  return PracticeConfig(
    kind: SessionKind.review,
    title: 'تقوية نقاط الضعف',
    questions: qs,
    accent: GC.blue,
    again: weakConfig,
  );
}

void openLessonIntro(BuildContext context, int li, {bool reviewOnly = false}) {
  Navigator.of(context).push(gameRoute(LessonIntroScreen(lessonIndex: li, reviewOnly: reviewOnly)));
}

void openPractice(BuildContext context, PracticeConfig cfg) {
  Navigator.of(context).push(gameRoute(PracticeScreen(config: cfg)));
}
