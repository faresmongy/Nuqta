import 'model.dart';

/// حكم على إجابة واحدة.
enum Verdict { correct, wrong, notSimplified }

/// إجابة اللاعب، بشكل يغطي أنواع الأسئلة الخمسة.
sealed class Answer {
  const Answer();
}

/// اختيار من متعدد أو صح/خطأ: فهرس الخيار الذي اختاره اللاعب.
class ChoiceAnswer extends Answer {
  final int index;
  const ChoiceAnswer(this.index);
}

/// إجابة مكتوبة بلوحة الأرقام.
class InputAnswer extends Answer {
  final String text;
  const InputAnswer(this.text);
}

/// ترتيب: مؤشرات العناصر الأصلية بالترتيب الذي وضعه اللاعب.
class OrderAnswer extends Answer {
  final List<int> order;
  const OrderAnswer(this.order);
}

/// توصيل: خريطة من فهرس اليمين إلى فهرس اليسار.
class MatchAnswer extends Answer {
  final Map<int, int> pairs;
  const MatchAnswer(this.pairs);
}

/// المكان الوحيد الذي يقرر إن كانت الإجابة صحيحة.
///
/// كل شاشة سؤال تبني [Answer] وتستدعي [check]؛ لا يوجد مقارنة إجابات في
/// طبقة العرض.
abstract final class AnswerChecker {
  static Verdict check(GameQuestion q, Answer answer) {
    switch (q.type) {
      case QType.choice:
      case QType.trueFalse:
        if (answer is! ChoiceAnswer) return Verdict.wrong;
        if (q.answerIndex < 0 || q.answerIndex >= q.options.length) return Verdict.wrong;
        return answer.index == q.answerIndex ? Verdict.correct : Verdict.wrong;

      case QType.input:
        if (answer is! InputAnswer) return Verdict.wrong;
        return _checkInput(q, answer.text);

      case QType.order:
        if (answer is! OrderAnswer) return Verdict.wrong;
        if (q.items.length <= 1 || answer.order.length != q.items.length) return Verdict.wrong;
        for (var i = 0; i < answer.order.length; i++) {
          if (answer.order[i] != i) return Verdict.wrong;
        }
        return Verdict.correct;

      case QType.match:
        if (answer is! MatchAnswer) return Verdict.wrong;
        if (q.pairs.isEmpty || answer.pairs.length != q.pairs.length) return Verdict.wrong;
        for (final e in answer.pairs.entries) {
          if (e.key != e.value) return Verdict.wrong;
        }
        return Verdict.correct;
    }
  }

  /// إجابة مكتوبة: تُقارن عدديًا، وكسر غير مختصر يُعدّ صحيحًا لكنه يحتاج تبسيطًا.
  static Verdict _checkInput(GameQuestion q, String raw) {
    if (q.answers.isEmpty) return Verdict.wrong;
    final got = parseNumber(raw);
    if (got == null) return Verdict.wrong;
    var matches = false;
    for (final a in q.answers) {
      final want = parseNumber(a);
      if (want != null && want == got) {
        matches = true;
        break;
      }
    }
    if (!matches) return Verdict.wrong;
    final s = normalizeDigits(raw).replaceAll(' ', '');
    if (s.contains('/')) {
      final parts = s.split('/');
      if (parts.length == 2) {
        final a = int.tryParse(parts[0].replaceAll('-', '').replaceAll('−', ''));
        final b = int.tryParse(parts[1]);
        if (a != null && b != null && gcd(a, b) > 1) return Verdict.notSimplified;
      }
    }
    return Verdict.correct;
  }
}
