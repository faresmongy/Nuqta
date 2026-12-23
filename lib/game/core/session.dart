import 'badges.dart';

/// أنواع الجلسات التي تُلعب في التطبيق.
enum SessionKind { lesson, boss, daily, arcade, review }

/// إجابة واحدة داخل جلسة: أي سؤال، وأي درس، وهل كانت صحيحة من أول محاولة.
class AnswerRecord {
  final String spec;
  final int lessonIndex;
  final bool firstTryCorrect;
  const AnswerRecord(this.spec, this.lessonIndex, this.firstTryCorrect);
}

/// خلاصة جلسة كاملة قبل حساب المكافآت.
class SessionSummary {
  final SessionKind kind;
  final int lessonIndex; // للدرس
  final int unitIndex; // للزعيم
  final List<AnswerRecord> records;
  final int maxCombo;
  final bool won;
  final int arcadeScore;
  const SessionSummary({
    required this.kind,
    this.lessonIndex = 0,
    this.unitIndex = 0,
    this.records = const [],
    this.maxCombo = 0,
    this.won = true,
    this.arcadeScore = 0,
  });

  int get correct => records.where((r) => r.firstTryCorrect).length;
  int get total => records.length;
}

/// نتيجة جلسة بعد حساب المكافآت، تُعرض في شاشة النتيجة.
class SessionOutcome {
  final int xp;
  final int gems;
  final int stars;
  final bool leveledUp;
  final int newLevel;
  final int streak;
  final bool streakIncreased;
  final List<BadgeDef> newBadges;
  final bool firstClear;
  final bool newArcadeRecord;

  /// هل نجح حفظ نتيجة الجلسة؟ false يعني أن التطبيق عرض النتيجة ولم يحفظها.
  final bool saved;
  const SessionOutcome({
    this.xp = 0,
    this.gems = 0,
    this.stars = 0,
    this.leveledUp = false,
    this.newLevel = 1,
    this.streak = 0,
    this.streakIncreased = false,
    this.newBadges = const [],
    this.firstClear = false,
    this.newArcadeRecord = false,
    this.saved = true,
  });
}
