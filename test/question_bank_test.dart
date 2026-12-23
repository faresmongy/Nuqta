import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/game/core/answer_checker.dart';
import 'package:nuqta_learning/game/core/model.dart';
import 'package:nuqta_learning/game/core/question_bank.dart';

void main() {
  test('كل مولّد يبني أسئلة سليمة وقابلة لإعادة البناء من المعرّف', () {
    for (var li = 0; li < allLessons.length; li++) {
      for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
        for (var seed = 1; seed <= 150; seed++) {
          final q = QuestionBank.generate(li, g, seed);
          final tag = 'درس $li مولّد $g بذرة $seed: ${q.prompt}';
          expect(q.prompt.trim(), isNotEmpty, reason: tag);
          expect(q.explanation, isNotEmpty, reason: tag);
          expect(q.hint, isNotEmpty, reason: tag);
          final text = '${q.prompt} ${q.explanation} ${q.options.join()} ${q.answers.join()}';
          expect(text.contains('null') || text.contains('NaN'), isFalse, reason: tag);
          final again = QuestionBank.fromSpec(q.spec)!;
          expect(again.prompt, q.prompt, reason: tag);
          expect(again.answerIndex, q.answerIndex, reason: tag);
          if (q.type == QType.choice) {
            expect(q.options.toSet().length, 4, reason: tag);
            expect(q.answerIndex, inInclusiveRange(0, 3), reason: tag);
          } else if (q.type == QType.input) {
            expect(AnswerChecker.check(q, InputAnswer(q.answers.first)), Verdict.correct, reason: tag);
          }
        }
      }
    }
  });

  test('الأسئلة الثابتة والجلسات', () {
    for (var li = 0; li < allLessons.length; li++) {
      for (var i = 0; i < QuestionBank.fixedCount(li); i++) {
        final q = QuestionBank.fixed(li, i);
        expect(q.prompt, isNotEmpty);
        if (q.type == QType.match) expect(q.pairs.length, 4);
        if (q.type == QType.order) expect(q.items.length, greaterThanOrEqualTo(3));
      }
      expect(QuestionBank.lessonSession(li, Random(li)).length, 10);
    }
    for (var u = 0; u < curriculum.length; u++) {
      expect(QuestionBank.bossSession(u, Random(u)).length, 12);
    }
    final a = QuestionBank.dailySession(DateTime(2026, 11, 29), []);
    final b = QuestionBank.dailySession(DateTime(2026, 11, 29), []);
    expect(a.map((q) => q.spec).toList(), b.map((q) => q.spec).toList());
    expect(QuestionBank.fromSpec('bad'), isNull);
  });

  test('فحص الإجابات المكتوبة', () {
    GameQuestion q(String a) => inputQ('س', a);
    Verdict check(GameQuestion question, String typed) => AnswerChecker.check(question, InputAnswer(typed));
    expect(check(q('3/4'), '0.75'), Verdict.correct);
    expect(check(q('3/4'), '6/8'), Verdict.notSimplified);
    expect(check(q('-5'), '−5'), Verdict.correct);
    expect(check(q('7'), '٧'), Verdict.correct);
    expect(check(q('7'), 'abc'), Verdict.wrong);
    expect(check(q('1/2'), '2'), Verdict.wrong);
  });
}
