import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/game/core/answer_checker.dart';
import 'package:nuqta_learning/game/core/model.dart';
import 'package:nuqta_learning/game/core/question_bank.dart';

// ═══════════════════════ محرّك حساب مستقل عن مولّدات الأسئلة ═══════════════════════
//
// الهدف: التحقق من صحة إجابات الأسئلة المولَّدة بحساب مستقل، لا بمقارنة السؤال
// بنفسه. يُحسب التعبير الرياضي من نص السؤال بكسر نسبي دقيق (Fr) ويُقارن
// بالإجابة المعلنة.

class _Parser {
  _Parser.withVars(this.src, this.vars);
  final String src;
  int i = 0;
  final Map<String, Fr> vars;

  String get _c => i < src.length ? src[i] : '';

  void _skip() {
    while (i < src.length && (src[i] == ' ' || src[i] == '\u00A0')) {
      i++;
    }
  }

  Fr? parseExpr() {
    var left = _term();
    if (left == null) return null;
    while (true) {
      _skip();
      final c = _c;
      if (c == '+' || c == '-') {
        i++;
        final right = _term();
        if (right == null) return null;
        left = c == '+' ? left! + right : left! - right;
      } else {
        return left;
      }
    }
  }

  Fr? _term() {
    var left = _factor();
    if (left == null) return null;
    while (true) {
      _skip();
      final c = _c;
      if (c == '×' || c == '÷' || c == '*' || c == '/') {
        i++;
        final right = _factor();
        if (right == null) return null;
        if (c == '÷' || c == '/') {
          if (right.n == 0) return null;
          left = left! / right;
        } else {
          left = left! * right;
        }
      } else {
        return left;
      }
    }
  }

  Fr? _factor() {
    _skip();
    final c = _c;
    if (c == '-') {
      i++;
      final v = _factor();
      return v == null ? null : Fr(-v.n, v.d);
    }
    if (c == '+') {
      i++;
      return _factor();
    }
    if (c == '(') {
      i++;
      final v = parseExpr();
      _skip();
      if (_c != ')') return null;
      i++;
      return v;
    }
    if (vars.containsKey(c) && !_isDigitAt(i + 1)) {
      i++;
      return vars[c];
    }
    // رقم أو كسر
    final start = i;
    while (i < src.length && (RegExp(r'[0-9]').hasMatch(src[i]) || src[i] == '.')) {
      i++;
    }
    if (i == start) return null;
    final numText = src.substring(start, i);
    if (_c == '/') {
      i++;
      final dStart = i;
      while (i < src.length && RegExp(r'[0-9]').hasMatch(src[i])) {
        i++;
      }
      if (i == dStart) return null;
      final d = int.parse(src.substring(dStart, i));
      if (d == 0) return null;
      final nText = numText;
      if (nText.contains('.')) return null;
      return Fr(int.parse(nText), d);
    }
    if (numText.contains('.')) {
      final parts = numText.split('.');
      final den = math.pow(10, parts[1].length).toInt();
      return Fr(int.parse(parts[0] + parts[1]), den);
    }
    return Fr(int.parse(numText));
  }

  bool _isDigitAt(int k) => k < src.length && RegExp(r'[0-9]').hasMatch(src[k]);
}

/// يحوّل نصًا رياضيًا إلى كسر، أو null إن لم يفهمه المحرّك.
Fr? evaluate(String expression, {Map<String, Fr> vars = const {}}) {
  final p = _Parser.withVars(expression, vars);
  final v = p.parseExpr();
  if (v == null) return null;
  p._skip();
  if (p.i != expression.length) return null; // بقي نص لم يُفهم
  return v;
}

/// يستخرج التعبير بعد آخر نقطتين أو بعد كلمة مفتاحية معروفة.
String? expressionAfterColon(String prompt) {
  final idx = prompt.lastIndexOf(':');
  if (idx < 0) return null;
  return prompt.substring(idx + 1).trim();
}

String? expressionAfter(String prompt, String marker) {
  final idx = prompt.indexOf(marker);
  if (idx < 0) return null;
  return prompt.substring(idx + marker.length).trim();
}

void main() {
  group('تحقق حسابي من الأسئلة المولَّدة', () {
    test('كل مولّد: فحص بنيوي كامل', () {
      var checked = 0;
      final failures = <String>[];
      for (var li = 0; li < allLessons.length; li++) {
        for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
          for (var seed = 1; seed <= 150; seed++) {
            final q = QuestionBank.generate(li, g, seed);
            final tag = 'درس $li مولّد $g بذرة $seed: ${q.prompt}';
            checked++;
            if (q.prompt.trim().isEmpty || q.hint.trim().isEmpty || q.explanation.trim().isEmpty) {
              failures.add('نص ناقص - $tag');
            }
            final text = '${q.prompt} ${q.explanation} ${q.options.join()} ${q.answers.join()}';
            if (text.contains('null') || text.contains('NaN') || text.contains('Infinity')) {
              failures.add('قيمة غير صالحة - $tag');
            }
            if (q.type == QType.choice) {
              if (q.options.length != 4) failures.add('عدد خيارات != 4 - $tag');
              if (q.options.toSet().length != q.options.length) failures.add('خيارات مكررة - $tag');
              if (q.answerIndex < 0 || q.answerIndex >= q.options.length) failures.add('فهرس إجابة خارج المدى - $tag');
              // لا يجوز أن يساوي خيار خاطئ قيمة الإجابة الصحيحة عدديًا.
              final correctValue = parseNumber(q.options[q.answerIndex]);
              if (correctValue != null) {
                for (var k = 0; k < q.options.length; k++) {
                  if (k == q.answerIndex) continue;
                  final v = parseNumber(q.options[k]);
                  if (v != null && v == correctValue) {
                    failures.add('خيار خاطئ يساوي الإجابة عدديًا (${q.options[k]}) - $tag');
                  }
                }
              }
            } else if (q.type == QType.input) {
              if (q.answers.isEmpty) {
                failures.add('سؤال كتابي بلا إجابة - $tag');
              } else if (AnswerChecker.check(q, InputAnswer(q.answers.first)) != Verdict.correct) {
                failures.add('الإجابة المعلنة لا تُقبل - $tag');
              }
            } else if (q.type == QType.order) {
              if (q.items.length < 2) failures.add('ترتيب بعنصر واحد - $tag');
              if (q.items.toSet().length != q.items.length) failures.add('عناصر ترتيب مكررة - $tag');
            } else if (q.type == QType.match) {
              if (q.pairs.length < 2) failures.add('توصيل بأقل من زوجين - $tag');
            }
            final again = QuestionBank.fromSpec(q.spec);
            if (again == null || again.prompt != q.prompt) failures.add('تعذّر إعادة البناء - $tag');
          }
        }
      }
      // ignore: avoid_print
      print('STRUCTURAL_CHECKED=$checked');
      expect(failures, isEmpty, reason: failures.take(20).join('\n'));
    });

    test('حساب التعبيرات: احسب / احسب بأبسط صورة', () {
      var verified = 0;
      var skipped = 0;
      final failures = <String>[];
      for (var li = 0; li < allLessons.length; li++) {
        for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
          for (var seed = 1; seed <= 120; seed++) {
            final q = QuestionBank.generate(li, g, seed);
            if (q.type != QType.input) continue;
            final after = expressionAfter(q.prompt, 'احسب بأبسط صورة:') ?? expressionAfter(q.prompt, 'احسب:');
            if (after == null) continue;
            final expected = evaluate(after);
            if (expected == null) {
              skipped++;
              continue;
            }
            final declared = parseNumber(q.answers.first);
            if (declared == null) {
              failures.add('إجابة غير رقمية (${q.answers.first}) - درس $li مولّد $g: ${q.prompt}');
              continue;
            }
            verified++;
            if (declared != expected) {
              failures.add('درس $li مولّد $g: ${q.prompt} → المعلن ${q.answers.first} والمحسوب $expected');
            }
            if (declared.toString() != q.answers.first) {
              failures.add('الإجابة ليست في أبسط صورة (${q.answers.first} بدل $declared) - درس $li مولّد $g');
            }
          }
        }
      }
      // ignore: avoid_print
      print('EXPRESSION_VERIFIED=$verified EXPRESSION_SKIPPED=$skipped');
      expect(failures, isEmpty, reason: failures.take(20).join('\n'));
    });

    test('التعويض في المقادير الجبرية: أوجد قيمة المقدار', () {
      var verified = 0;
      var skipped = 0;
      final failures = <String>[];
      for (var li = 0; li < allLessons.length; li++) {
        for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
          for (var seed = 1; seed <= 120; seed++) {
            final q = QuestionBank.generate(li, g, seed);
            if (q.type != QType.input) continue;
            final marker = 'أوجد قيمة المقدار';
            if (!q.prompt.contains(marker) || !q.prompt.contains('عندما')) continue;
            final body = q.prompt.substring(q.prompt.indexOf(marker) + marker.length);
            final whenIdx = body.indexOf('عندما');
            final exprText = body.substring(0, whenIdx).trim();
            final condText = body.substring(whenIdx);
            final vars = <String, Fr>{};
            for (final m in RegExp(r'([\u0621-\u064A])\s*=\s*(-?\d+)').allMatches(condText)) {
              vars[m.group(1)!] = Fr(int.parse(m.group(2)!));
            }
            if (vars.isEmpty) {
              skipped++;
              continue;
            }
            // "4س + 2" → "4×س + 2"
            final prepared = exprText.replaceAllMapped(RegExp(r'(\d)\s*([\u0621-\u064A])'), (m) => '${m.group(1)}×${m.group(2)}');
            final expected = evaluate(prepared, vars: vars);
            if (expected == null) {
              skipped++;
              continue;
            }
            final declared = parseNumber(q.answers.first);
            if (declared == null) continue;
            verified++;
            if (declared != expected) {
              failures.add('درس $li مولّد $g: ${q.prompt} → المعلن ${q.answers.first} والمحسوب $expected');
            }
          }
        }
      }
      // ignore: avoid_print
      print('SUBSTITUTION_VERIFIED=$verified SUBSTITUTION_SKIPPED=$skipped');
      expect(failures, isEmpty, reason: failures.take(20).join('\n'));
    });

    test('حل المعادلات: التعويض في الطرفين', () {
      var verified = 0;
      var skipped = 0;
      final failures = <String>[];
      for (var li = 0; li < allLessons.length; li++) {
        for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
          for (var seed = 1; seed <= 120; seed++) {
            final q = QuestionBank.generate(li, g, seed);
            if (q.type != QType.input) continue;
            final marker = 'أوجد قيمة س:';
            final marker2 = 'حلّ المعادلة:';
            final after = expressionAfter(q.prompt, marker) ?? expressionAfter(q.prompt, marker2);
            if (after == null || !after.contains('=')) continue;
            final parts = after.split('=');
            if (parts.length != 2) continue;
            final declared = parseNumber(q.answers.first);
            if (declared == null) {
              skipped++;
              continue;
            }
            final vars = {'س': declared};
            Fr? prepare(String s) => evaluate(s.replaceAllMapped(RegExp(r'(\d)\s*س'), (m) => '${m.group(1)}×س'), vars: vars);
            final lhs = prepare(parts[0].trim());
            final rhs = prepare(parts[1].trim());
            if (lhs == null || rhs == null) {
              skipped++;
              continue;
            }
            verified++;
            if (lhs != rhs) {
              failures.add('درس $li مولّد $g: ${q.prompt} → س = ${q.answers.first} لا يحقق المعادلة ($lhs ≠ $rhs)');
            }
          }
        }
      }
      // ignore: avoid_print
      print('EQUATION_VERIFIED=$verified EQUATION_SKIPPED=$skipped');
      expect(failures, isEmpty, reason: failures.take(20).join('\n'));
    });

    test('التناسب: الضرب التبادلي', () {
      var verified = 0;
      var skipped = 0;
      final failures = <String>[];
      for (var li = 0; li < allLessons.length; li++) {
        for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
          for (var seed = 1; seed <= 120; seed++) {
            final q = QuestionBank.generate(li, g, seed);
            if (q.type != QType.input) continue;
            final after = expressionAfter(q.prompt, 'التناسب:');
            if (after == null || !after.contains('=')) continue;
            final parts = after.split('=');
            if (parts.length != 2) continue;
            final declared = parseNumber(q.answers.first);
            if (declared == null) continue;
            final vars = {'س': declared};
            Fr? prepare(String s) => evaluate(s.replaceAllMapped(RegExp(r'(\d)\s*س'), (m) => '${m.group(1)}×س'), vars: vars);
            final lhs = prepare(parts[0].trim());
            final rhs = prepare(parts[1].trim());
            if (lhs == null || rhs == null) {
              skipped++;
              continue;
            }
            verified++;
            if (lhs != rhs) {
              failures.add('درس $li مولّد $g: ${q.prompt} → س = ${q.answers.first} لا يحقق التناسب ($lhs ≠ $rhs)');
            }
          }
        }
      }
      // ignore: avoid_print
      print('PROPORTION_VERIFIED=$verified PROPORTION_SKIPPED=$skipped');
      expect(failures, isEmpty, reason: failures.take(20).join('\n'));
    });
  });
}
