import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/game/core/model.dart';
import 'package:nuqta_learning/game/core/question_bank.dart';

/// مولّد عشوائي يسجّل أكبر عدد يسحبه المولّد، لنتأكد أن كل مستوى يبقى
/// داخل مداه العددي.
class RecordingRng extends Rng {
  RecordingRng(int seed) : super(seed);

  int biggest = 0;

  void _note(int v) => biggest = math.max(biggest, v.abs());

  @override
  int between(int a, int b) {
    _note(a);
    _note(b);
    return super.between(a, b);
  }

  @override
  T pick<T>(List<T> list) {
    for (final v in list) {
      if (v is int) _note(v);
      if (v is List) {
        for (final inner in v) {
          if (inner is int) _note(inner);
        }
      }
    }
    return super.pick(list);
  }
}

/// أقصى عدد يسحبه كل مولّد (مفتاحه "درس:مولّد") كما هو مسجّل من الكود
/// الحالي على 60 بذرة. الغرض: لو بدأ مولّد في مستوى معيّن يخرج عن مداه
/// الرقمي المسجّل، يفشل الاختبار. تغيير الرقم عن قصد يعني أن مدى المستوى
/// تغيّر، ووقتها يُحدَّث هذا الجدول مع التغيير.
const Map<String, int> recordedNumberRange = {
  '0:0': 9,
  '0:1': 9,
  '0:2': 9,
  '0:3': 9,
  '0:4': 9,
  '0:5': 9,
  '0:6': 12,
  '1:0': 500000,
  '1:1': 500,
  '1:2': 500,
  '1:3': 15,
  '1:4': 90,
  '1:5': 30,
  '1:6': 50,
  '1:7': 12,
  '1:8': 100,
  '1:9': 5,
  '2:0': 3,
  '2:1': 3,
  '2:2': 15,
  '2:3': 9,
  '2:4': 9,
  '2:5': 0,
  '2:6': 40,
  '3:0': 15,
  '3:1': 9,
  '3:2': 12,
  '3:3': 5,
  '3:4': 0,
  '3:5': 15,
  '3:6': 26,
  '3:7': 9,
  '3:8': 20,
  '3:9': 10,
  '4:0': 12,
  '4:1': 12,
  '4:2': 12,
  '4:3': 12,
  '4:4': 12,
  '4:5': 0,
  '4:6': 10,
  '4:7': 9,
  '4:8': 12,
  '5:0': 9,
  '5:1': 20,
  '5:2': 9,
  '5:3': 212,
  '5:4': 9,
  '5:5': 9,
  '5:6': 14,
  '5:7': 9,
  '5:8': 6,
  '6:0': 20,
  '6:1': 12,
  '6:2': 15,
  '6:3': 9,
  '6:4': 9,
  '6:5': 20,
  '6:6': 12,
  '6:7': 12,
  '6:8': 20,
  '6:9': 9,
  '7:0': 12,
  '7:1': 12,
  '7:2': 12,
  '7:3': 50,
  '7:4': 9,
  '7:5': 10,
  '7:6': 0,
  '8:0': 20,
  '8:1': 20,
  '8:2': 7,
  '8:3': 6,
  '8:4': 9,
  '8:5': 20,
  '8:6': 6,
  '8:7': 20,
  '9:0': 90,
  '9:1': 75,
  '9:2': 15,
  '9:3': 180,
  '9:4': 9,
  '9:5': 120,
  '9:6': 50,
  '10:0': 350,
  '10:1': 85,
  '10:2': 160,
  '10:3': 120,
  '10:4': 40,
  '10:5': 18,
  '10:6': 18,
  '10:7': 350,
  '11:0': 0,
  '11:1': 150,
  '11:2': 150,
  '11:3': 40,
  '11:4': 40,
  '11:5': 0,
  '12:0': 80,
  '12:1': 80,
  '12:2': 17,
  '12:3': 5,
  '12:4': 130,
  '12:5': 60,
  '12:6': 60,
  '12:7': 75,
  '12:8': 12,
  '13:0': 120,
  '13:1': 0,
  '13:2': 140,
  '13:3': 20,
  '13:4': 20,
  '13:5': 6,
  '13:6': 0,
  '13:7': 40,
  '13:8': 15,
  '14:0': 12,
  '14:1': 24,
  '14:2': 14,
  '14:3': 10,
  '14:4': 150,
  '14:5': 24,
  '14:6': 10,
  '14:7': 360,
  '15:0': 9,
  '15:1': 8,
  '15:2': 8,
  '15:3': 6,
  '15:4': 7,
  '15:5': 0,
  '15:6': 6,
  '15:7': 9,
};

void main() {
  test('every generator declares a level from 1 to 3 and the question carries it', () {
    for (var li = 0; li < allLessons.length; li++) {
      for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
        final level = QuestionBank.generatorLevel(li, g);
        expect(level, inInclusiveRange(1, 3), reason: 'درس $li مولّد $g');
        final q = QuestionBank.generate(li, g, 7);
        expect(q.level, level, reason: 'درس $li مولّد $g');
      }
    }
  });

  test('every generator stays inside the number range recorded for its level', () {
    for (var li = 0; li < allLessons.length; li++) {
      for (var g = 0; g < QuestionBank.generatorCount(li); g++) {
        final key = '$li:$g';
        final recorded = recordedNumberRange[key];
        expect(recorded, isNotNull, reason: 'لا يوجد مدى مسجّل للمولّد $key');
        final level = QuestionBank.generatorLevel(li, g);
        var biggest = 0;
        for (var seed = 1; seed <= 60; seed++) {
          final rng = RecordingRng(seed);
          final q = QuestionBank.buildWith(li, g, rng);
          biggest = math.max(biggest, rng.biggest);
          expect(rng.biggest, lessThanOrEqualTo(recorded!),
              reason: 'درس $li مولّد $g (مستوى $level) بذرة $seed سحب ${rng.biggest}: ${q.prompt}');
        }
        expect(biggest, recorded, reason: 'المدى المسجّل للمولّد $key تغيّر');
      }
    }
  });

  test('a random question stays inside the requested level window', () {
    for (var li = 0; li < allLessons.length; li++) {
      final random = math.Random(li + 1);
      for (var i = 0; i < 120; i++) {
        final easy = QuestionBank.randomGenerated(li, random, maxLevel: 1);
        expect(easy.level, 1, reason: 'درس $li: ${easy.prompt}');
        final hard = QuestionBank.randomGenerated(li, random, minLevel: 2);
        expect(hard.level, greaterThanOrEqualTo(2), reason: 'درس $li: ${hard.prompt}');
        final mid = QuestionBank.randomGenerated(li, random, minLevel: 2, maxLevel: 2);
        expect(mid.level, 2, reason: 'درس $li: ${mid.prompt}');
      }
    }
  });

  test('a lesson session runs from easy to hard and never repeats a prompt', () {
    for (var li = 0; li < allLessons.length; li++) {
      final session = QuestionBank.lessonSession(li, math.Random(li));
      expect(session.length, 10);
      expect(session.map((q) => q.prompt).toSet().length, session.length, reason: 'درس $li');
      for (var i = 1; i < session.length; i++) {
        expect(session[i].level, greaterThanOrEqualTo(session[i - 1].level), reason: 'درس $li');
      }
    }
  });

  test('a boss session only uses medium and hard questions from its own unit', () {
    for (var u = 0; u < curriculum.length; u++) {
      final session = QuestionBank.bossSession(u, math.Random(u));
      expect(session.length, 12);
      final lessons = <int>{};
      var offset = 0;
      for (var i = 0; i < u; i++) {
        offset += curriculum[i].lessons.length;
      }
      for (var i = 0; i < curriculum[u].lessons.length; i++) {
        lessons.add(offset + i);
      }
      for (final q in session) {
        expect(q.level, greaterThanOrEqualTo(2), reason: q.prompt);
        expect(lessons.contains(q.lessonIndex), isTrue, reason: q.prompt);
      }
    }
  });

  test('the daily challenge is the same for everyone on the same day', () {
    final a = QuestionBank.dailySession(DateTime(2026, 12, 23), []);
    final b = QuestionBank.dailySession(DateTime(2026, 12, 23), []);
    final c = QuestionBank.dailySession(DateTime(2026, 12, 24), []);
    expect(a.map((q) => q.spec).toList(), b.map((q) => q.spec).toList());
    expect(a.map((q) => q.spec).toList(), isNot(c.map((q) => q.spec).toList()));
    for (final q in a) {
      expect(q.level, lessThanOrEqualTo(2));
    }
  });

  test('an arcade question is always quick to answer', () {
    final random = math.Random(5);
    for (var i = 0; i < 200; i++) {
      final q = QuestionBank.arcadeQuestion(random, [0, 3, 5]);
      expect(q.isQuick, isTrue, reason: q.prompt);
      expect(q.level, lessThanOrEqualTo(2), reason: q.prompt);
    }
  });

  test('a review session rebuilds saved questions and drops unknown specs', () {
    final specs = [
      QuestionBank.generate(0, 0, 42).spec,
      QuestionBank.fixed(2, 0).spec,
      'not-a-spec',
      '99:0:1',
    ];
    final rebuilt = QuestionBank.reviewSession(specs);
    expect(rebuilt.length, 2);
    expect(rebuilt.first.prompt, QuestionBank.generate(0, 0, 42).prompt);
  });

  test('malformed or out-of-range specs return null, they do not throw', () {
    for (final spec in ['', 'bad', '1:2', '1:2:3:4', '-1:0:1', '99:0:1', '0:999:1', '0:F:999']) {
      expect(QuestionBank.fromSpec(spec), isNull, reason: spec);
    }
  });
}
