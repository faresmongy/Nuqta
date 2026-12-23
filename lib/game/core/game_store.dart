import 'package:flutter/foundation.dart';

import '../../data/curriculum.dart';
import '../../data/prefs_store.dart';
import '../../services/progress_store.dart';
import 'badges.dart';
import 'levels.dart';
import 'session.dart';
import 'shop.dart';

int dayNumber(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

class GameStore extends ChangeNotifier {
  GameStore._();
  static final GameStore instance = GameStore._();

  PrefsStore? _prefs;
  final ProgressStore progress = ProgressStore.instance;

  bool onboarded = false;
  String name = '';
  int colorIndex = 0;
  int hatIndex = 0;
  Set<String> owned = {'c0', 'h0'};
  int gems = 0;
  int streak = 0;
  int bestStreak = 0;
  int lastPlayDay = 0;
  int dailyDoneDay = 0;
  int dailyCount = 0;
  int arcadeBest = 0;
  int totalCorrect = 0;
  int totalAnswered = 0;
  int perfectSessions = 0;
  int sessions = 0;
  int bestCombo = 0;
  int mistakesCleared = 0;
  Set<int> bossesDefeated = {};
  Set<String> badges = {};
  List<String> mistakes = [];
  List<double> mastery = List<double>.filled(totalLessons, 0);
  List<int> attempts = List<int>.filled(totalLessons, 0);

  DateTime Function() now = DateTime.now;

  Future<void> load() async {
    final p = _prefs = await PrefsStore.open();
    onboarded = p.boolOr('g_onboarded', false);
    name = p.stringOr('g_name', '');
    colorIndex = p.intOr('g_color', 0).clamp(0, mascotColors.length - 1).toInt();
    hatIndex = p.intOr('g_hat', 0).clamp(0, 6).toInt();
    owned = {'c0', 'h0', ...p.listOr('g_owned')};
    gems = p.intOr('g_gems', 0).clamp(0, 1000000).toInt();
    streak = p.intOr('g_streak', 0);
    bestStreak = p.intOr('g_best_streak', 0);
    lastPlayDay = p.intOr('g_last_day', 0);
    dailyDoneDay = p.intOr('g_daily_day', 0);
    dailyCount = p.intOr('g_daily_count', 0);
    arcadeBest = p.intOr('g_arcade', 0);
    totalCorrect = p.intOr('g_correct', 0);
    totalAnswered = p.intOr('g_answered', 0);
    perfectSessions = p.intOr('g_perfect', 0);
    sessions = p.intOr('g_sessions', 0);
    bestCombo = p.intOr('g_combo', 0);
    mistakesCleared = p.intOr('g_cleared', 0);
    bossesDefeated = p.listOr('g_boss').map(int.tryParse).whereType<int>().toSet();
    badges = p.listOr('g_badges').toSet();
    mistakes = p.listOr('g_mistakes').toList();
    // ترحيل: نحتفظ بما حفظه اللاعب ونكمل الناقص، بدل إسقاط القائمة كلها
    // لو تغيّر عدد الدروس بين إصدارين.
    mastery = List<double>.filled(totalLessons, 0);
    attempts = List<int>.filled(totalLessons, 0);
    final m = p.listOr('g_mastery');
    for (var i = 0; i < totalLessons && i < m.length; i++) {
      mastery[i] = (double.tryParse(m[i]) ?? 0).clamp(0, 1).toDouble();
    }
    final a = p.listOr('g_attempts');
    for (var i = 0; i < totalLessons && i < a.length; i++) {
      attempts[i] = int.tryParse(a[i]) ?? 0;
    }
    if (m.isNotEmpty && m.length != totalLessons) {
      await p.setStringList('g_mastery', mastery.map((e) => e.toStringAsFixed(3)).toList());
    }
    if (a.isNotEmpty && a.length != totalLessons) {
      await p.setStringList('g_attempts', attempts.map((e) => '$e').toList());
    }
    if (_expireStreak()) await _save();
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setBool('g_onboarded', onboarded);
    await p.setString('g_name', name);
    await p.setInt('g_color', colorIndex);
    await p.setInt('g_hat', hatIndex);
    await p.setStringList('g_owned', owned.toList());
    await p.setInt('g_gems', gems);
    await p.setInt('g_streak', streak);
    await p.setInt('g_best_streak', bestStreak);
    await p.setInt('g_last_day', lastPlayDay);
    await p.setInt('g_daily_day', dailyDoneDay);
    await p.setInt('g_daily_count', dailyCount);
    await p.setInt('g_arcade', arcadeBest);
    await p.setInt('g_correct', totalCorrect);
    await p.setInt('g_answered', totalAnswered);
    await p.setInt('g_perfect', perfectSessions);
    await p.setInt('g_sessions', sessions);
    await p.setInt('g_combo', bestCombo);
    await p.setInt('g_cleared', mistakesCleared);
    await p.setStringList('g_boss', bossesDefeated.map((e) => '$e').toList());
    await p.setStringList('g_badges', badges.toList());
    await p.setStringList('g_mistakes', mistakes);
    await p.setStringList('g_mastery', mastery.map((e) => e.toStringAsFixed(3)).toList());
    await p.setStringList('g_attempts', attempts.map((e) => '$e').toList());
  }

  /// يمسح الحالة المحفوظة ويعيد الافتراضيات (طريق الخروج من بيانات تالفة).
  Future<void> reset() async {
    onboarded = false;
    name = '';
    colorIndex = 0;
    hatIndex = 0;
    owned = {'c0', 'h0'};
    gems = 0;
    streak = 0;
    bestStreak = 0;
    lastPlayDay = 0;
    dailyDoneDay = 0;
    dailyCount = 0;
    arcadeBest = 0;
    totalCorrect = 0;
    totalAnswered = 0;
    perfectSessions = 0;
    sessions = 0;
    bestCombo = 0;
    mistakesCleared = 0;
    bossesDefeated = {};
    badges = {};
    mistakes = [];
    mastery = List<double>.filled(totalLessons, 0);
    attempts = List<int>.filled(totalLessons, 0);
    await _save();
    notifyListeners();
  }

  // ───────────── مشتقات ─────────────
  int get xp => progress.xp;
  int get level => levelForXp(xp);
  int get xpIntoLevel => xp - xpForLevelStart(level);
  int get xpSpan => xpForLevelStart(level + 1) - xpForLevelStart(level);
  double get levelProgress => xpSpan == 0 ? 0 : (xpIntoLevel / xpSpan).clamp(0, 1).toDouble();
  String get title => titleForLevel(level);

  bool get dailyDoneToday => dailyDoneDay == dayNumber(now());

  bool isLessonUnlocked(int i) => i <= 0 || progress.starsForLesson(i - 1) >= 1;

  int unitOffset(int unitIndex) {
    var o = 0;
    for (var u = 0; u < unitIndex; u++) {
      o += curriculum[u].lessons.length;
    }
    return o;
  }

  bool isBossUnlocked(int unitIndex) {
    final o = unitOffset(unitIndex);
    for (var i = 0; i < curriculum[unitIndex].lessons.length; i++) {
      if (progress.starsForLesson(o + i) < 1) return false;
    }
    return true;
  }

  int get nextLessonIndex {
    for (var i = 0; i < totalLessons; i++) {
      if (progress.starsForLesson(i) < 1) return i;
    }
    return totalLessons - 1;
  }

  /// الدروس التي بدأها اللاعب (للتحدي اليومي والسباق).
  List<int> get playedLessons {
    final l = <int>[];
    for (var i = 0; i < totalLessons; i++) {
      if (progress.starsForLesson(i) >= 1 || attempts[i] > 0) l.add(i);
    }
    return l;
  }

  /// أضعف الدروس إتقانًا (من بين ما جرّبه اللاعب).
  List<int> get weakestLessons {
    final l = playedLessons..sort((a, b) => mastery[a].compareTo(mastery[b]));
    return l.take(3).toList();
  }

  BadgeStats get badgeStats {
    var threeStars = 0;
    for (var i = 0; i < totalLessons; i++) {
      if (progress.starsForLesson(i) >= 3) threeStars++;
    }
    return BadgeStats(
      lessonsDone: progress.completedLessons,
      totalStars: progress.totalStars,
      level: level,
      streak: streak,
      bestStreak: bestStreak,
      totalCorrect: totalCorrect,
      perfectSessions: perfectSessions,
      bossesDefeated: bossesDefeated.length,
      arcadeBest: arcadeBest,
      bestCombo: bestCombo,
      dailyCount: dailyCount,
      mistakesCleared: mistakesCleared,
      gems: gems,
      sessions: sessions,
      threeStarLessons: threeStars,
      totalLessons: totalLessons,
    );
  }

  /// يصفّر السلسلة لو انقطعت، ويعيد true لو تغيّرت حتى تُحفظ.
  bool _expireStreak() {
    if (lastPlayDay == 0 || streak == 0) return false;
    final today = now();
    final last = _fromDay(lastPlayDay);
    final diff = DateTime(today.year, today.month, today.day).difference(DateTime(last.year, last.month, last.day)).inDays;
    if (diff <= 1) return false;
    streak = 0;
    return true;
  }

  DateTime _fromDay(int d) => DateTime(d ~/ 10000, (d ~/ 100) % 100, d % 100);

  // ───────────── أفعال ─────────────
  Future<void> completeOnboarding(String playerName, int color) async {
    name = playerName.trim();
    colorIndex = color.clamp(0, mascotColors.length - 1).toInt();
    onboarded = true;
    await _save();
    notifyListeners();
  }

  Future<void> rename(String playerName) async {
    name = playerName.trim();
    await _save();
    notifyListeners();
  }

  /// يشتري عنصرًا أو يجهّزه. يعيد false إن لم تكفِ الجواهر.
  Future<bool> buyOrEquip(ShopItem item, {required bool isColor}) async {
    if (!owned.contains(item.id)) {
      if (gems < item.price) return false;
      gems -= item.price;
      owned.add(item.id);
    }
    if (isColor) {
      colorIndex = item.index;
    } else {
      hatIndex = item.index;
    }
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> spendGems(int amount) async {
    gems = (gems - amount).clamp(0, 1000000).toInt();
    await _save();
    notifyListeners();
  }

  /// يسجّل نتيجة جلسة ويحسب المكافآت.
  ///
  /// كل الحساب يجري في الذاكرة أولًا، ثم يُحفظ المتجران معًا. لو فشل أي حفظ
  /// ترجع الحالة كما كانت، فلا يُحفظ نصف تقدم.
  Future<SessionOutcome> finishSession(SessionSummary s) async {
    final gameBefore = _snapshot();
    final progressBefore = progress.snapshot();
    try {
      return await _applySession(s);
    } catch (_) {
      _restore(gameBefore);
      progress.restore(progressBefore);
      rethrow;
    }
  }

  Future<SessionOutcome> _applySession(SessionSummary s) async {
    final oldLevel = level;
    final correct = s.correct;
    final total = s.total;

    // ── التقدم والأخطاء ──
    for (final r in s.records) {
      totalAnswered++;
      if (r.firstTryCorrect) totalCorrect++;
      final li = r.lessonIndex;
      if (li >= 0 && li < totalLessons) {
        attempts[li]++;
        mastery[li] = (mastery[li] * .8 + (r.firstTryCorrect ? 1.0 : 0.0) * .2).clamp(0, 1).toDouble();
      }
      if (r.firstTryCorrect) {
        if (s.kind == SessionKind.review && mistakes.remove(r.spec)) mistakesCleared++;
      } else if (!mistakes.contains(r.spec)) {
        mistakes.insert(0, r.spec);
      }
    }
    if (mistakes.length > 60) mistakes = mistakes.sublist(0, 60);
    if (s.maxCombo > bestCombo) bestCombo = s.maxCombo;
    sessions++;

    // ── السلسلة اليومية ──
    final today = dayNumber(now());
    var streakIncreased = false;
    if (lastPlayDay != today) {
      final yesterday = dayNumber(now().subtract(const Duration(days: 1)));
      streak = lastPlayDay == yesterday ? streak + 1 : 1;
      lastPlayDay = today;
      streakIncreased = true;
      if (streak > bestStreak) bestStreak = streak;
    }

    // ── المكافآت ──
    var xp = 0;
    var gain = 0;
    var stars = 0;
    var firstClear = false;
    var newRecord = false;
    final comboBonus = (s.maxCombo >= 3 ? (s.maxCombo * 2).clamp(0, 20) : 0).toInt();

    switch (s.kind) {
      case SessionKind.lesson:
        stars = s.won ? starsForScore(correct, total) : 0;
        xp = correct * 10 + comboBonus + (s.won ? 20 : 0) + (stars == 3 ? 15 : 0);
        gain = stars * 3 + (correct == total ? 5 : 0);
        final before = progress.starsForLesson(s.lessonIndex);
        firstClear = before < 1 && stars >= 1;
        if (firstClear) gain += 10;
        if (before >= 3) {
          xp = xp ~/ 2;
          gain = gain ~/ 3;
        }
      case SessionKind.boss:
        xp = correct * 8 + comboBonus + (s.won ? 80 : 10);
        gain = s.won ? 30 : 3;
        if (s.won && bossesDefeated.add(s.unitIndex)) {
          gain += 20;
          firstClear = true;
        } else if (s.won) {
          xp = xp ~/ 2;
          gain = 8;
        }
      case SessionKind.daily:
        xp = correct * 10 + 30;
        gain = 10 + correct * 2;
        if (dailyDoneDay != today) {
          dailyDoneDay = today;
          dailyCount++;
          gain += 10;
        } else {
          xp = xp ~/ 3;
          gain = 2;
        }
      case SessionKind.arcade:
        xp = s.arcadeScore * 4;
        gain = s.arcadeScore ~/ 3;
        if (s.arcadeScore > arcadeBest) {
          arcadeBest = s.arcadeScore;
          newRecord = s.arcadeScore > 0;
          gain += 5;
        }
      case SessionKind.review:
        xp = correct * 8;
        gain = correct ~/ 2;
    }
    // تُكتب الخبرة مرة واحدة بعد حساب كل شيء.
    if (s.kind == SessionKind.lesson) {
      await progress.recordLesson(index: s.lessonIndex, stars: stars, gainedXp: xp);
    } else {
      await progress.addXp(xp);
    }

    gems += gain;

    if (total > 0 && correct == total && s.won && (s.kind == SessionKind.lesson || s.kind == SessionKind.boss || s.kind == SessionKind.daily)) {
      perfectSessions++;
    }

    // ── الشارات ──
    final stats = badgeStats;
    final fresh = <BadgeDef>[];
    for (final b in allBadges) {
      if (!badges.contains(b.id) && b.earned(stats)) {
        badges.add(b.id);
        fresh.add(b);
        gems += 5;
      }
    }

    await _save();
    final newLevel = level;
    notifyListeners();
    return SessionOutcome(
      xp: xp,
      gems: gain + fresh.length * 5,
      stars: stars,
      leveledUp: newLevel > oldLevel,
      newLevel: newLevel,
      streak: streak,
      streakIncreased: streakIncreased,
      newBadges: fresh,
      firstClear: firstClear,
      newArcadeRecord: newRecord,
    );
  }

  GameSnapshot _snapshot() => (
        totalAnswered: totalAnswered,
        totalCorrect: totalCorrect,
        attempts: List<int>.from(attempts),
        mastery: List<double>.from(mastery),
        mistakes: List<String>.from(mistakes),
        mistakesCleared: mistakesCleared,
        bestCombo: bestCombo,
        sessions: sessions,
        streak: streak,
        bestStreak: bestStreak,
        lastPlayDay: lastPlayDay,
        dailyDoneDay: dailyDoneDay,
        dailyCount: dailyCount,
        arcadeBest: arcadeBest,
        perfectSessions: perfectSessions,
        gems: gems,
        badges: Set<String>.from(badges),
        bossesDefeated: Set<int>.from(bossesDefeated),
      );

  void _restore(GameSnapshot g) {
    totalAnswered = g.totalAnswered;
    totalCorrect = g.totalCorrect;
    attempts = List<int>.from(g.attempts);
    mastery = List<double>.from(g.mastery);
    mistakes = List<String>.from(g.mistakes);
    mistakesCleared = g.mistakesCleared;
    bestCombo = g.bestCombo;
    sessions = g.sessions;
    streak = g.streak;
    bestStreak = g.bestStreak;
    lastPlayDay = g.lastPlayDay;
    dailyDoneDay = g.dailyDoneDay;
    dailyCount = g.dailyCount;
    arcadeBest = g.arcadeBest;
    perfectSessions = g.perfectSessions;
    gems = g.gems;
    badges = Set<String>.from(g.badges);
    bossesDefeated = Set<int>.from(g.bossesDefeated);
    notifyListeners();
  }
}

typedef GameSnapshot = ({
  int totalAnswered,
  int totalCorrect,
  List<int> attempts,
  List<double> mastery,
  List<String> mistakes,
  int mistakesCleared,
  int bestCombo,
  int sessions,
  int streak,
  int bestStreak,
  int lastPlayDay,
  int dailyDoneDay,
  int dailyCount,
  int arcadeBest,
  int perfectSessions,
  int gems,
  Set<String> badges,
  Set<int> bossesDefeated,
});
