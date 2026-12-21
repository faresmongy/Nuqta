import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/utils/bidi.dart';

const lri = '\u2066';
const pdi = '\u2069';

void main() {
  group('bidiMath', () {
    test('wraps arithmetic so signs and operand order survive RTL text', () {
      expect(bidiMath('ما ناتج (-5) + 8؟'), 'ما ناتج $lri(-5) + 8$pdi؟');
      expect(bidiMath('ما ناتج 3/4 - 1/2؟'), 'ما ناتج $lri' '3/4 - 1/2$pdi؟');
    });

    test('keeps ordered pairs and sets together', () {
      expect(bidiMath('في (3، -2) ربع'), 'في $lri(3، -2)$pdi ربع');
      expect(bidiMath('أ ∩ ب = {3}'), '$lri' 'أ ∩ ب = {3}$pdi');
    });

    test('keeps decimals and trailing sentence punctuation outside', () {
      expect(bidiMath('إذن 5.5س = 77.'), 'إذن $lri' '5.5س = 77$pdi.');
    });

    test('does not touch plain Arabic sentences', () {
      const plain = 'التقاطع هو العناصر المشتركة فقط (الستة عشر).';
      expect(bidiMath(plain), plain);
      expect(bidiMath(''), '');
    });

    test('never changes visible characters anywhere in the curriculum', () {
      for (final lesson in allLessons) {
        final texts = <String>[
          lesson.hook,
          lesson.concept,
          lesson.example,
          lesson.formula,
          ...lesson.steps,
          ...lesson.objectives,
          for (final q in lesson.questions) ...[q.prompt, q.hint, q.explanation, ...q.options],
        ];
        for (final t in texts) {
          expect(stripBidi(bidiMath(t)), t, reason: 'lesson ${lesson.id}');
          final opens = lri.allMatches(bidiMath(t)).length;
          final closes = pdi.allMatches(bidiMath(t)).length;
          expect(opens, closes, reason: 'unbalanced isolates in ${lesson.id}');
        }
      }
    });
  });

  test('ltrNumber isolates a signed number', () {
    expect(ltrNumber(-3), '$lri-3$pdi');
    expect(stripBidi(ltrNumber(12)), '12');
  });
}
