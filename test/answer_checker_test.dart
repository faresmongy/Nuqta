import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/game/core/answer_checker.dart';
import 'package:nuqta_learning/game/core/model.dart';

void main() {
  group('اختيار من متعدد', () {
    final q = choiceQ(Rng(1), 'ما ناتج 2 + 2؟', '4', ['3', '5', '6']);

    test('الفهرس الصحيح', () {
      expect(AnswerChecker.check(q, ChoiceAnswer(q.answerIndex)), Verdict.correct);
    });

    test('فهرس خطأ', () {
      final wrong = (q.answerIndex + 1) % q.options.length;
      expect(AnswerChecker.check(q, ChoiceAnswer(wrong)), Verdict.wrong);
    });

    test('فهرس خارج المدى لا يرمي استثناء', () {
      expect(AnswerChecker.check(q, ChoiceAnswer(99)), Verdict.wrong);
      expect(AnswerChecker.check(q, const ChoiceAnswer(-1)), Verdict.wrong);
    });

    test('نوع إجابة مختلف يُعدّ خطأ', () {
      expect(AnswerChecker.check(q, const InputAnswer('4')), Verdict.wrong);
      expect(AnswerChecker.check(q, const OrderAnswer([0])), Verdict.wrong);
      expect(AnswerChecker.check(q, const MatchAnswer({})), Verdict.wrong);
    });
  });

  group('صح أم خطأ', () {
    final t = tfQ('2 + 2 = 4', true);
    final f = tfQ('2 + 2 = 5', false);

    test('صح', () => expect(AnswerChecker.check(t, ChoiceAnswer(t.answerIndex)), Verdict.correct));
    test('خطأ', () => expect(AnswerChecker.check(f, ChoiceAnswer(f.answerIndex)), Verdict.correct));
    test('الإجابة العكسية', () => expect(AnswerChecker.check(t, const ChoiceAnswer(1)), Verdict.wrong));
  });

  group('إجابة مكتوبة', () {
    Verdict check(String answer, String typed) => AnswerChecker.check(inputQ('س', answer), InputAnswer(typed));

    test('رقم صحيح', () => expect(check('7', '7'), Verdict.correct));
    test('أرقام عربية وهندية', () {
      expect(check('7', '٧'), Verdict.correct);
      expect(check('7', '۷'), Verdict.correct);
    });
    test('كسر مكافئ', () {
      expect(check('3/4', '0.75'), Verdict.correct);
      expect(check('0.5', '1/2'), Verdict.correct);
    });
    test('كسر غير مختصر', () {
      expect(check('3/4', '6/8'), Verdict.notSimplified);
      expect(check('2', '4/2'), Verdict.notSimplified);
    });
    test('إشارات سالبة بأشكال مختلفة', () {
      expect(check('-5', '−5'), Verdict.correct);
      expect(check('-5', ' -5 '), Verdict.correct);
    });
    test('إجابات بديلة', () {
      final q = inputQ('س', '8', alt: ['٨']);
      expect(AnswerChecker.check(q, const InputAnswer('8')), Verdict.correct);
    });
    test('نص غير رقمي', () {
      expect(check('7', 'abc'), Verdict.wrong);
      expect(check('7', ''), Verdict.wrong);
      expect(check('7', '7/0'), Verdict.wrong);
    });
    test('سؤال بلا إجابات محفوظة لا يرمي استثناء', () {
      const q = GameQuestion(type: QType.input, prompt: 'س');
      expect(AnswerChecker.check(q, const InputAnswer('5')), Verdict.wrong);
    });
  });

  group('ترتيب', () {
    final q = orderQ('رتّب', ['أولًا', 'ثانيًا', 'ثالثًا']);

    test('الترتيب الصحيح', () => expect(AnswerChecker.check(q, const OrderAnswer([0, 1, 2])), Verdict.correct));
    test('ترتيب مقلوب', () => expect(AnswerChecker.check(q, const OrderAnswer([2, 1, 0])), Verdict.wrong));
    test('ترتيب ناقص', () => expect(AnswerChecker.check(q, const OrderAnswer([0, 1])), Verdict.wrong));
    test('عنصر واحد لا يُعدّ إجابة كاملة', () {
      final one = orderQ('رتّب', ['وحيد']);
      expect(AnswerChecker.check(one, const OrderAnswer([0])), Verdict.wrong);
    });
  });

  group('توصيل', () {
    final q = matchQ('وصّل', [
      ['أ', '1'],
      ['ب', '2'],
    ]);

    test('كل الأزواج صحيحة', () => expect(AnswerChecker.check(q, const MatchAnswer({0: 0, 1: 1})), Verdict.correct));
    test('زوجان متبادلان', () => expect(AnswerChecker.check(q, const MatchAnswer({0: 1, 1: 0})), Verdict.wrong));
    test('توصيل ناقص', () => expect(AnswerChecker.check(q, const MatchAnswer({0: 0})), Verdict.wrong));
  });

  test('نص الإجابة الصحيحة لا يرمي استثناء لو البيانات ناقصة', () {
    const empty = GameQuestion(type: QType.input, prompt: 'س');
    expect(empty.correctText, '');
    const choice = GameQuestion(type: QType.choice, prompt: 'س', options: ['أ'], answerIndex: 5);
    expect(choice.correctText, '');
  });
}
