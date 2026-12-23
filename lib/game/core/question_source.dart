import 'dart:math';

import 'model.dart';
import 'question_bank.dart';

/// طبقة الأسئلة كما تراها طبقة العرض.
///
/// الشاشات تعتمد على هذا الواجهة بدل استدعاء [QuestionBank] مباشرة، فيمكن
/// استبدال مصدر الأسئلة في الاختبارات، وتغيير المولّد دون لمس أي واجهة.
abstract class QuestionSource {
  const QuestionSource();

  /// يعيد بناء سؤال مولَّد من الدرس ورقم المولّد والبذرة.
  GameQuestion generate(int lessonIndex, int generator, int seed);

  /// سؤال ثابت (من الكتاب، صح/خطأ، ترتيب، توصيل).
  GameQuestion fixed(int lessonIndex, int index);

  /// يعيد بناء سؤال من معرّفه، أو null إن كان المعرّف تالفًا.
  GameQuestion? fromSpec(String spec);

  /// سؤال مولَّد عشوائي داخل مدى المستويات المطلوب.
  GameQuestion randomGenerated(
    int lessonIndex,
    Random random, {
    int minLevel = 1,
    int maxLevel = 3,
    Set<int>? avoid,
  });

  int generatorCount(int lessonIndex);

  int fixedCount(int lessonIndex);

  /// جلسة تدريب درس.
  List<GameQuestion> lessonSession(int lessonIndex, Random random, {int count = 10});

  /// معركة زعيم على دروس وحدة كاملة.
  List<GameQuestion> bossSession(int unitIndex, Random random, {int count = 12});

  /// التحدي اليومي، ثابت لكل الطلاب في اليوم نفسه.
  List<GameQuestion> dailySession(DateTime date, List<int> lessons, {int count = 5});

  /// سؤال سريع لسباق الدقيقة.
  GameQuestion arcadeQuestion(Random random, List<int> lessons);

  /// إعادة بناء أسئلة معمل الأخطاء من معرّفاتها.
  List<GameQuestion> reviewSession(List<String> specs);

  /// جلسة تقوية نقاط الضعف على الدروس الأضعف.
  List<GameQuestion> weakSession(List<int> lessons, Random random, {int count = 10});
}

/// المصدر الحقيقي: بنك الأسئلة المضمّن في التطبيق.
class BankQuestionSource extends QuestionSource {
  const BankQuestionSource();

  @override
  GameQuestion generate(int lessonIndex, int generator, int seed) => QuestionBank.generate(lessonIndex, generator, seed);

  @override
  GameQuestion fixed(int lessonIndex, int index) => QuestionBank.fixed(lessonIndex, index);

  @override
  GameQuestion? fromSpec(String spec) => QuestionBank.fromSpec(spec);

  @override
  GameQuestion randomGenerated(int lessonIndex, Random random, {int minLevel = 1, int maxLevel = 3, Set<int>? avoid}) =>
      QuestionBank.randomGenerated(lessonIndex, random, minLevel: minLevel, maxLevel: maxLevel, avoid: avoid);

  @override
  int generatorCount(int lessonIndex) => QuestionBank.generatorCount(lessonIndex);

  @override
  int fixedCount(int lessonIndex) => QuestionBank.fixedCount(lessonIndex);

  @override
  List<GameQuestion> lessonSession(int lessonIndex, Random random, {int count = 10}) =>
      QuestionBank.lessonSession(lessonIndex, random, count: count);

  @override
  List<GameQuestion> bossSession(int unitIndex, Random random, {int count = 12}) =>
      QuestionBank.bossSession(unitIndex, random, count: count);

  @override
  List<GameQuestion> dailySession(DateTime date, List<int> lessons, {int count = 5}) =>
      QuestionBank.dailySession(date, lessons, count: count);

  @override
  GameQuestion arcadeQuestion(Random random, List<int> lessons) => QuestionBank.arcadeQuestion(random, lessons);

  @override
  List<GameQuestion> reviewSession(List<String> specs) => QuestionBank.reviewSession(specs);

  @override
  List<GameQuestion> weakSession(List<int> lessons, Random random, {int count = 10}) {
    final pool = lessons.isEmpty ? const [0] : lessons;
    final out = <GameQuestion>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard < 100) {
      guard++;
      final q = randomGenerated(pool[random.nextInt(pool.length)], random);
      if (seen.add(q.prompt)) out.add(q);
    }
    return out;
  }
}
