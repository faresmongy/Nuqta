import 'dart:math';

import '../../data/curriculum.dart';
import 'fixed_content.dart';
import 'gen_unit1.dart';
import 'gen_unit23.dart';
import 'gen_unit4.dart';
import 'model.dart';

/// بنك الأسئلة. كل سؤال له [GameQuestion.spec] يعيد بناءه بالضبط:
///   "درس:ق:بذرة"  → سؤال مولَّد
///   "درس:F:رقم"   → سؤال ثابت (كتاب/صح وخطأ/ترتيب/توصيل)
class QuestionBank {
  QuestionBank._();

  static final List<List<Gen>> _gens = [
    lessonProportion(),
    lessonApplications(),
    lessonSets(),
    lessonIntegers(),
    lessonRationals(),
    lessonExpressions(),
    lessonEquations(),
    lessonData(),
    lessonMean(),
    lessonPie(),
    lessonAngles(),
    lessonParallel(),
    lessonTriangle(),
    lessonQuads(),
    lessonPolygons(),
    lessonCoords(),
  ];

  static const int tfPerLesson = 5;

  static int generatorCount(int lesson) => _gens[lesson].length;
  static int get totalGenerators => _gens.fold(0, (s, g) => s + g.length);

  // ───────────── الأسئلة الثابتة ─────────────
  static int _bookCount(int li) => allLessons[li].questions.length;
  static int fixedCount(int li) => _bookCount(li) + tfPerLesson + 2;
  static int get totalFixed => List.generate(_gens.length, fixedCount).fold(0, (a, b) => a + b);

  static GameQuestion fixed(int li, int i) {
    if (li < 0 || li >= allLessons.length) {
      throw ArgumentError.value(li, 'li', 'رقم درس غير موجود');
    }
    if (i < 0 || i >= fixedCount(li)) {
      throw RangeError.range(i, 0, fixedCount(li) - 1, 'i', 'رقم سؤال ثابت غير موجود');
    }
    final lesson = allLessons[li];
    final b = _bookCount(li);
    final spec = '$li:F:$i';
    if (i < b) {
      final q = lesson.questions[i];
      final r = Rng(li * 1000 + i);
      final order = r.shuffled(List.generate(q.options.length, (k) => k));
      return GameQuestion(
        spec: spec,
        lessonIndex: li,
        type: QType.choice,
        level: 2,
        prompt: q.prompt,
        options: order.map((k) => q.options[k]).toList(),
        answerIndex: order.indexOf(q.answerIndex),
        hint: q.hint,
        explanation: q.explanation,
      );
    }
    if (i < b + tfPerLesson) {
      final t = fixedTrueFalse[li][i - b];
      return tfQ(t[0] as String, t[1] as bool, hint: 'فكّر في التعريف أو القاعدة.', expl: t[2] as String)
          .withMeta(spec: spec, lessonIndex: li);
    }
    if (i == b + tfPerLesson) {
      return orderQ('رتّب خطوات الحل بالترتيب الصحيح (${lesson.title})', lesson.steps,
              hint: 'ابدأ بما يُعطى وانتهِ بالتحقق من الناتج.', expl: 'الترتيب الصحيح: ${lesson.steps.join(' ثم ')}')
          .withMeta(spec: spec, lessonIndex: li);
    }
    final m = fixedMatch[li];
    final pairs = (m[1] as List).map((p) => (p as List).cast<String>()).toList();
    return matchQ(m[0] as String, pairs, hint: 'ابدأ بالأزواج التي تعرفها جيدًا.', expl: 'راجع الأزواج الصحيحة في الأعلى.')
        .withMeta(spec: spec, lessonIndex: li);
  }

  static bool isBookIndex(int li, int i) => i < _bookCount(li);

  // ───────────── الأسئلة المولَّدة ─────────────
  static GameQuestion generate(int li, int g, int seed) {
    if (li < 0 || li >= _gens.length) {
      throw ArgumentError.value(li, 'li', 'رقم درس غير موجود');
    }
    if (g < 0 || g >= _gens[li].length) {
      throw RangeError.range(g, 0, _gens[li].length - 1, 'g', 'رقم مولّد غير موجود');
    }
    final gen = _gens[li][g];
    final q = gen.build(Rng(seed));
    return q.withMeta(spec: '$li:$g:$seed', lessonIndex: li, level: gen.level);
  }

  /// للاختبارات: يبني السؤال بمولّد عشوائي يوفّره الاختبار (ليسجّل المدى).
  static GameQuestion buildWith(int li, int g, Rng rng) {
    if (li < 0 || li >= _gens.length) {
      throw ArgumentError.value(li, 'li', 'رقم درس غير موجود');
    }
    if (g < 0 || g >= _gens[li].length) {
      throw RangeError.range(g, 0, _gens[li].length - 1, 'g', 'رقم مولّد غير موجود');
    }
    final gen = _gens[li][g];
    return gen.build(rng).withMeta(spec: '$li:$g:test', lessonIndex: li, level: gen.level);
  }

  /// مستوى المولّد (1 سهل، 2 متوسط، 3 صعب).
  static int generatorLevel(int li, int g) => _gens[li][g].level;

  /// يعيد بناء سؤال من معرّفه. يعيد null إن كان المعرّف تالفًا.
  static GameQuestion? fromSpec(String spec) {
    try {
      final p = spec.split(':');
      if (p.length != 3) return null;
      final li = int.parse(p[0]);
      if (li < 0 || li >= _gens.length) return null;
      if (p[1] == 'F') {
        final i = int.parse(p[2]);
        if (i < 0 || i >= fixedCount(li)) return null;
        return fixed(li, i);
      }
      final g = int.parse(p[1]);
      if (g < 0 || g >= _gens[li].length) return null;
      return generate(li, g, int.parse(p[2]));
    } catch (_) {
      return null;
    }
  }

  static GameQuestion randomGenerated(int li, Random random, {int minLevel = 1, int maxLevel = 3, Set<int>? avoid}) {
    final idx = <int>[];
    for (var g = 0; g < _gens[li].length; g++) {
      final lv = _gens[li][g].level;
      if (lv >= minLevel && lv <= maxLevel) idx.add(g);
    }
    if (idx.isEmpty) idx.addAll(List.generate(_gens[li].length, (g) => g));
    final pool = avoid == null ? idx : idx.where((g) => !avoid.contains(g)).toList();
    final g = (pool.isEmpty ? idx : pool)[random.nextInt((pool.isEmpty ? idx : pool).length)];
    return generate(li, g, random.nextInt(1 << 30));
  }

  // ───────────── الجلسات ─────────────

  /// جلسة تدريب درس: من السهل إلى الصعب، وتتنوع أنواعها.
  static List<GameQuestion> lessonSession(int li, Random random, {int count = 10}) {
    final out = <GameQuestion>[];
    final b = _bookCount(li);
    final rng = Rng.from(random);

    final book = rng.sample(List.generate(b, (i) => i), 2);
    for (final i in book) {
      out.add(fixed(li, i));
    }
    out.add(fixed(li, b + random.nextInt(tfPerLesson)));
    out.add(fixed(li, b + tfPerLesson + (random.nextBool() ? 0 : 1)));

    final order = rng.shuffled(List.generate(_gens[li].length, (g) => g));
    var k = 0;
    final seen = out.map((q) => q.prompt).toSet();
    var guard = 0;
    while (out.length < count && guard < 200) {
      guard++;
      final g = order[k % order.length];
      k++;
      final q = generate(li, g, random.nextInt(1 << 30));
      if (seen.add(q.prompt)) out.add(q);
    }
    // ترتيب من السهل إلى الصعب مع خلط داخل كل مستوى
    final keyed = out.map((q) => MapEntry(q.level * 10 + random.nextDouble() * 9, q)).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return keyed.map((e) => e.value).toList();
  }

  /// معركة الزعيم: أسئلة أصعب من دروس الوحدة كلها.
  static List<GameQuestion> bossSession(int unitIndex, Random random, {int count = 12}) {
    final unit = curriculum[unitIndex];
    var offset = 0;
    for (var u = 0; u < unitIndex; u++) {
      offset += curriculum[u].lessons.length;
    }
    final lessons = List.generate(unit.lessons.length, (i) => offset + i);
    final out = <GameQuestion>[];
    final seen = <String>{};
    var guard = 0;
    var cursor = random.nextInt(lessons.length);
    while (out.length < count && guard < 300) {
      guard++;
      final li = lessons[cursor % lessons.length];
      cursor++;
      final q = randomGenerated(li, random, minLevel: 2);
      if (seen.add(q.prompt)) out.add(q);
    }
    out.shuffle(random);
    return out;
  }

  /// التحدي اليومي: ثابت طوال اليوم لكل الطلاب.
  static List<GameQuestion> dailySession(DateTime date, List<int> lessons, {int count = 5}) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final random = Random(seed);
    final pool = lessons.isEmpty ? List.generate(_gens.length, (i) => i) : lessons;
    final out = <GameQuestion>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard < 100) {
      guard++;
      final li = pool[random.nextInt(pool.length)];
      final q = randomGenerated(li, random, maxLevel: 2);
      if (seen.add(q.prompt)) out.add(q);
    }
    return out;
  }

  /// سؤال سريع (اختيار أو صح/خطأ) لسباق الدقيقة.
  static GameQuestion arcadeQuestion(Random random, List<int> lessons) {
    final pool = lessons.isEmpty ? List.generate(_gens.length, (i) => i) : lessons;
    for (var t = 0; t < 40; t++) {
      final li = pool[random.nextInt(pool.length)];
      final q = randomGenerated(li, random, maxLevel: 2);
      if (q.isQuick) return q;
    }
    final li = pool[random.nextInt(pool.length)];
    final b = _bookCount(li);
    return fixed(li, random.nextInt(b + tfPerLesson));
  }

  static List<GameQuestion> reviewSession(List<String> specs) {
    final out = <GameQuestion>[];
    for (final s in specs) {
      final q = fromSpec(s);
      if (q != null) out.add(q);
    }
    return out;
  }
}
