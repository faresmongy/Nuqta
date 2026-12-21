/// لقطة من إحصاءات اللاعب تُستخدم لتحديد الشارات المستحقة.
class BadgeStats {
  final int lessonsDone;
  final int totalStars;
  final int level;
  final int streak;
  final int bestStreak;
  final int totalCorrect;
  final int perfectSessions;
  final int bossesDefeated;
  final int arcadeBest;
  final int bestCombo;
  final int dailyCount;
  final int mistakesCleared;
  final int gems;
  final int sessions;
  final int threeStarLessons;
  final int totalLessons;
  const BadgeStats({
    this.lessonsDone = 0,
    this.totalStars = 0,
    this.level = 1,
    this.streak = 0,
    this.bestStreak = 0,
    this.totalCorrect = 0,
    this.perfectSessions = 0,
    this.bossesDefeated = 0,
    this.arcadeBest = 0,
    this.bestCombo = 0,
    this.dailyCount = 0,
    this.mistakesCleared = 0,
    this.gems = 0,
    this.sessions = 0,
    this.threeStarLessons = 0,
    this.totalLessons = 16,
  });
}

class BadgeDef {
  final String id;
  final String emoji;
  final String title;
  final String description;
  final bool Function(BadgeStats s) earned;
  const BadgeDef(this.id, this.emoji, this.title, this.description, this.earned);
}

final List<BadgeDef> allBadges = [
  BadgeDef('first', '🚀', 'أول خطوة', 'أنهِ أول جلسة تدريب', (s) => s.sessions >= 1),
  BadgeDef('half', '🧭', 'نصف الرحلة', 'اجتز 8 دروس', (s) => s.lessonsDone >= 8),
  BadgeDef('all', '🎓', 'أتممت المنهج', 'اجتز كل الدروس', (s) => s.lessonsDone >= s.totalLessons),
  BadgeDef('star1', '⭐', 'نجمة لامعة', 'احصل على 3 نجوم في درس', (s) => s.threeStarLessons >= 1),
  BadgeDef('star5', '🌟', 'سماء مزدحمة', 'احصل على 3 نجوم في 5 دروس', (s) => s.threeStarLessons >= 5),
  BadgeDef('stars30', '🌠', 'جامع النجوم', 'اجمع 30 نجمة', (s) => s.totalStars >= 30),
  BadgeDef('streak3', '🔥', 'شرارة', 'العب 3 أيام متتالية', (s) => s.bestStreak >= 3),
  BadgeDef('streak7', '🔥', 'لهب مستمر', 'العب 7 أيام متتالية', (s) => s.bestStreak >= 7),
  BadgeDef('streak14', '☄️', 'نيزك', 'العب 14 يومًا متتاليًا', (s) => s.bestStreak >= 14),
  BadgeDef('c100', '🎯', 'مئة إجابة', '100 إجابة صحيحة', (s) => s.totalCorrect >= 100),
  BadgeDef('c500', '🏹', 'رامي ماهر', '500 إجابة صحيحة', (s) => s.totalCorrect >= 500),
  BadgeDef('c1000', '🏆', 'ألف إجابة', '1000 إجابة صحيحة', (s) => s.totalCorrect >= 1000),
  BadgeDef('perfect1', '💎', 'بلا أخطاء', 'أنهِ جلسة دون أي خطأ', (s) => s.perfectSessions >= 1),
  BadgeDef('perfect5', '👑', 'عقل لا يخطئ', '5 جلسات دون أخطاء', (s) => s.perfectSessions >= 5),
  BadgeDef('combo5', '⚡', 'سلسلة 5', 'أجب 5 إجابات صحيحة متتالية', (s) => s.bestCombo >= 5),
  BadgeDef('combo10', '🌪️', 'سلسلة 10', 'أجب 10 إجابات صحيحة متتالية', (s) => s.bestCombo >= 10),
  BadgeDef('boss1', '👾', 'قاهر الزعيم', 'اهزم أول زعيم', (s) => s.bossesDefeated >= 1),
  BadgeDef('boss4', '🐉', 'سيد العوالم', 'اهزم زعماء العوالم الأربعة', (s) => s.bossesDefeated >= 4),
  BadgeDef('speed10', '⏱️', 'سريع', 'اجمع 10 نقاط في سباق الدقيقة', (s) => s.arcadeBest >= 10),
  BadgeDef('speed20', '🚄', 'برق', 'اجمع 20 نقطة في سباق الدقيقة', (s) => s.arcadeBest >= 20),
  BadgeDef('daily1', '📅', 'تحدي اليوم', 'أنهِ تحديًا يوميًا', (s) => s.dailyCount >= 1),
  BadgeDef('daily7', '🗓️', 'مواظب', 'أنهِ 7 تحديات يومية', (s) => s.dailyCount >= 7),
  BadgeDef('level5', '🥉', 'المستوى 5', 'اصل إلى المستوى 5', (s) => s.level >= 5),
  BadgeDef('level10', '🥇', 'المستوى 10', 'اصل إلى المستوى 10', (s) => s.level >= 10),
  BadgeDef('fixer', '🔧', 'مُصلح الأخطاء', 'صحّح 10 أخطاء قديمة في معمل الأخطاء', (s) => s.mistakesCleared >= 10),
  BadgeDef('rich', '💰', 'صاحب كنز', 'اجمع 200 جوهرة', (s) => s.gems >= 200),
];
