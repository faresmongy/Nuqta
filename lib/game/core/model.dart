import 'dart:math';

/// أنواع الأسئلة في اللعبة.
enum QType { choice, trueFalse, input, order, match }

/// نتيجة فحص إجابة مكتوبة.
enum CheckResult { correct, wrong, notSimplified }

/// سؤال واحد داخل اللعبة. كل سؤال يحمل [spec] يعيد توليده بالضبط
/// (مهم لبنك الأخطاء والتحدي اليومي).
class GameQuestion {
  final String spec;
  final int lessonIndex;
  final QType type;
  final int level; // 1 سهل، 2 متوسط، 3 صعب
  final String prompt;
  final List<String> options; // للاختيار وصح/خطأ
  final int answerIndex;
  final List<String> answers; // للإجابة المكتوبة (الأولى هي المعروضة)
  final String unit;
  final List<String> items; // للترتيب: الترتيب الصحيح
  final List<List<String>> pairs; // للتوصيل: [يمين، يسار]
  final String hint;
  final String explanation;

  const GameQuestion({
    this.spec = '',
    this.lessonIndex = 0,
    required this.type,
    this.level = 1,
    required this.prompt,
    this.options = const [],
    this.answerIndex = 0,
    this.answers = const [],
    this.unit = '',
    this.items = const [],
    this.pairs = const [],
    this.hint = '',
    this.explanation = '',
  });

  GameQuestion withMeta({required String spec, required int lessonIndex, int? level}) => GameQuestion(
        spec: spec,
        lessonIndex: lessonIndex,
        type: type,
        level: level ?? this.level,
        prompt: prompt,
        options: options,
        answerIndex: answerIndex,
        answers: answers,
        unit: unit,
        items: items,
        pairs: pairs,
        hint: hint,
        explanation: explanation,
      );

  /// النص الذي يُعرض كإجابة صحيحة بعد الخطأ.
  String get correctText {
    switch (type) {
      case QType.choice:
      case QType.trueFalse:
        return options[answerIndex];
      case QType.input:
        return unit.isEmpty ? answers.first : '${answers.first} $unit';
      case QType.order:
        return items.join(' ← ');
      case QType.match:
        return pairs.map((p) => '${p[0]} = ${p[1]}').join('  •  ');
    }
  }

  bool get isQuick => type == QType.choice || type == QType.trueFalse;
}

/// غلاف بسيط حول Random بدوال مناسبة لبناء الأسئلة.
class Rng {
  final Random r;
  Rng(int seed) : r = Random(seed);
  Rng.from(this.r);

  int between(int a, int b) => a + r.nextInt(b - a + 1);
  T pick<T>(List<T> list) => list[r.nextInt(list.length)];
  bool chance([double p = .5]) => r.nextDouble() < p;
  List<T> shuffled<T>(Iterable<T> it) {
    final l = it.toList();
    l.shuffle(r);
    return l;
  }

  List<T> sample<T>(List<T> list, int n) => shuffled(list).take(n).toList();
  int nonZero(int a, int b) {
    var v = 0;
    while (v == 0) {
      v = between(a, b);
    }
    return v;
  }
}

// ───────────────────────── كسور نسبية ─────────────────────────

int gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a;
}

/// كسر نسبي مختصر دائمًا (المقام موجب).
class Fr {
  final int n;
  final int d;
  const Fr._(this.n, this.d);

  factory Fr(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('zero denominator');
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = gcd(n, d);
    if (g > 1) {
      n ~/= g;
      d ~/= g;
    }
    return Fr._(n, d);
  }

  Fr operator +(Fr o) => Fr(n * o.d + o.n * d, d * o.d);
  Fr operator -(Fr o) => Fr(n * o.d - o.n * d, d * o.d);
  Fr operator *(Fr o) => Fr(n * o.n, d * o.d);
  Fr operator /(Fr o) => Fr(n * o.d, d * o.n);
  bool get isInt => d == 1;
  double get value => n / d;
  int compareTo(Fr o) => (n * o.d).compareTo(o.n * d);

  @override
  bool operator ==(Object other) => other is Fr && other.n == n && other.d == d;
  @override
  int get hashCode => Object.hash(n, d);
  @override
  String toString() => d == 1 ? '$n' : '$n/$d';
}

// ───────────────────────── فحص الإجابات المكتوبة ─────────────────────────

String normalizeDigits(String value) {
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  const easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
  var result = value;
  for (var i = 0; i < 10; i++) {
    result = result.replaceAll(arabicIndic[i], '$i').replaceAll(easternArabicIndic[i], '$i');
  }
  return result;
}

/// يحوّل نصًا مثل "-3" أو "2.5" أو "7/2" إلى كسر؛ ويعيد null إن لم يكن عددًا.
Fr? parseNumber(String raw) {
  var s = normalizeDigits(raw)
      .replaceAll('−', '-')
      .replaceAll('–', '-')
      .replaceAll('٫', '.')
      .replaceAll(',', '.')
      .replaceAll(' ', '');
  if (s.isEmpty) return null;
  if (s.contains('/')) {
    final parts = s.split('/');
    if (parts.length != 2) return null;
    final a = _parseDecimal(parts[0]);
    final b = _parseDecimal(parts[1]);
    if (a == null || b == null || b.n == 0) return null;
    return a / b;
  }
  return _parseDecimal(s);
}

Fr? _parseDecimal(String s) {
  final m = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$').firstMatch(s);
  if (m == null) return null;
  final neg = m.group(1) == '-';
  final whole = m.group(2)!;
  final frac = m.group(3) ?? '';
  if (whole.length + frac.length > 9) return null;
  var num = int.parse(whole + frac);
  var den = 1;
  for (var i = 0; i < frac.length; i++) {
    den *= 10;
  }
  if (neg) num = -num;
  return Fr(num, den);
}

CheckResult checkInput(GameQuestion q, String raw) {
  final got = parseNumber(raw);
  if (got == null) return CheckResult.wrong;
  var matches = false;
  for (final a in q.answers) {
    final want = parseNumber(a);
    if (want != null && want == got) {
      matches = true;
      break;
    }
  }
  if (!matches) return CheckResult.wrong;
  final s = normalizeDigits(raw).replaceAll(' ', '');
  if (s.contains('/')) {
    final parts = s.split('/');
    final a = int.tryParse(parts[0].replaceAll('-', '').replaceAll('−', ''));
    final b = int.tryParse(parts[1]);
    if (a != null && b != null && gcd(a, b) > 1) return CheckResult.notSimplified;
  }
  return CheckResult.correct;
}

// ───────────────────────── بناء الأسئلة ─────────────────────────

String n(num v) {
  if (v is int) return '$v';
  final d = v.toDouble();
  if (d == d.roundToDouble()) return '${d.round()}';
  var s = d.toStringAsFixed(2);
  while (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}

/// عدد بين قوسين إن كان سالبًا: (-5)
String sg(int v) => v < 0 ? '($v)' : '$v';

String coef(int a) => a == 1 ? '' : (a == -1 ? '-' : '$a');

/// تعبير خطي: 3س + 5 ، س - 4 ، -2س + 7
String lin(int a, int b, [String v = 'س']) {
  final head = '${coef(a)}$v';
  if (b == 0) return head;
  return b > 0 ? '$head + $b' : '$head - ${-b}';
}

/// مجموعة بصيغة السرد: {1، 2، 3}
String setStr(Iterable<int> items) {
  final l = items.toList()..sort();
  if (l.isEmpty) return '∅';
  return '{${l.join('، ')}}';
}

List<String> _uniqWrongs(String correct, Iterable<String> cands) {
  final seen = <String>{correct};
  final out = <String>[];
  for (final c in cands) {
    if (seen.add(c)) out.add(c);
  }
  return out;
}

GameQuestion choiceQ(Rng r, String prompt, String correct, Iterable<String> wrongs,
    {String hint = '', String expl = '', int level = 1}) {
  final w = _uniqWrongs(correct, wrongs);
  if (w.length < 3) {
    throw StateError('مشتتات غير كافية للسؤال: $prompt');
  }
  final opts = r.shuffled([correct, ...r.sample(w, 3)]);
  return GameQuestion(
    type: QType.choice,
    level: level,
    prompt: prompt,
    options: opts,
    answerIndex: opts.indexOf(correct),
    hint: hint,
    explanation: expl,
  );
}

/// أخطاء شائعة حول عدد صحيح: مجاورات وعكس إشارة وأضعاف.
List<String> numWrongs(Rng r, int c, {bool allowNegative = true}) {
  final raw = <int>[c + 1, c - 1, c + 2, c - 2, c + 10, c - 10, c * 2, c + 5, c - 5, if (allowNegative) -c];
  final ok = raw.where((v) => v != c && (allowNegative || v >= 0)).toList();
  return r.shuffled(ok).map((v) => '$v').toList();
}

GameQuestion tfQ(String statement, bool truth, {String hint = '', String expl = '', int level = 1}) => GameQuestion(
      type: QType.trueFalse,
      level: level,
      prompt: statement,
      options: const ['صح', 'خطأ'],
      answerIndex: truth ? 0 : 1,
      hint: hint,
      explanation: expl,
    );

GameQuestion inputQ(String prompt, String answer,
        {String unit = '', String hint = '', String expl = '', int level = 1, List<String> alt = const []}) =>
    GameQuestion(
      type: QType.input,
      level: level,
      prompt: prompt,
      answers: [answer, ...alt],
      unit: unit,
      hint: hint,
      explanation: expl,
    );

GameQuestion orderQ(String prompt, List<String> items, {String hint = '', String expl = '', int level = 2}) => GameQuestion(
      type: QType.order,
      level: level,
      prompt: prompt,
      items: items,
      hint: hint,
      explanation: expl,
    );

GameQuestion matchQ(String prompt, List<List<String>> pairs, {String hint = '', String expl = '', int level = 2}) => GameQuestion(
      type: QType.match,
      level: level,
      prompt: prompt,
      pairs: pairs,
      hint: hint,
      explanation: expl,
    );

typedef QBuilder = GameQuestion Function(Rng r);

class Gen {
  final int level;
  final QBuilder build;
  const Gen(this.level, this.build);
}
