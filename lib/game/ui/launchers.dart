import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/curriculum.dart';
import '../core/game_store.dart';
import '../core/session.dart';
import '../core/question_source.dart';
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

PracticeConfig lessonConfig(int li, {QuestionSource source = const BankQuestionSource()}) {
  final u = unitOfLesson(li);
  return PracticeConfig(
    kind: SessionKind.lesson,
    title: allLessons[li].title,
    lessonIndex: li,
    unitIndex: u,
    questions: source.lessonSession(li, Random()),
    lives: 5,
    accent: GC.world(u),
    again: () => lessonConfig(li, source: source),
  );
}

Widget lessonPracticeScreen(int li, {QuestionSource source = const BankQuestionSource()}) =>
    PracticeScreen(config: lessonConfig(li, source: source));

PracticeConfig bossConfig(int unit, {QuestionSource source = const BankQuestionSource()}) => PracticeConfig(
      kind: SessionKind.boss,
      title: 'زعيم ${curriculum[unit].title}',
      unitIndex: unit,
      questions: source.bossSession(unit, Random()),
      lives: 3,
      accent: GC.world(unit),
      boss: true,
      again: () => bossConfig(unit, source: source),
    );

PracticeConfig dailyConfig({QuestionSource source = const BankQuestionSource()}) {
  final store = GameStore.instance;
  final played = store.playedLessons;
  return PracticeConfig(
    kind: SessionKind.daily,
    title: 'تحدّي اليوم',
    questions: source.dailySession(store.now(), played.isEmpty ? [0] : played),
    accent: GC.orange,
  );
}

PracticeConfig reviewConfig({QuestionSource source = const BankQuestionSource()}) {
  final store = GameStore.instance;
  final specs = store.mistakes.take(10).toList();
  return PracticeConfig(
    kind: SessionKind.review,
    title: 'معمل الأخطاء',
    questions: source.reviewSession(specs),
    accent: GC.red,
  );
}

PracticeConfig weakConfig({QuestionSource source = const BankQuestionSource()}) {
  final store = GameStore.instance;
  return PracticeConfig(
    kind: SessionKind.review,
    title: 'تقوية نقاط الضعف',
    questions: source.weakSession(store.weakestLessons, Random()),
    accent: GC.blue,
    again: () => weakConfig(source: source),
  );
}

void openLessonIntro(BuildContext context, int li, {bool reviewOnly = false}) {
  Navigator.of(context).push(gameRoute(LessonIntroScreen(lessonIndex: li, reviewOnly: reviewOnly)));
}

void openPractice(BuildContext context, PracticeConfig cfg) {
  Navigator.of(context).push(gameRoute(PracticeScreen(config: cfg)));
}
