import 'package:flutter/material.dart';

import '../../utils/bidi.dart';
import '../core/game_store.dart';
import '../core/session.dart';
import '../core/model.dart';
import 'fx.dart';
import '../core/answer_checker.dart';
import 'question_views.dart';
import 'result_screen.dart';

class PracticeConfig {
  final SessionKind kind;
  final String title;
  final int lessonIndex;
  final int unitIndex;
  final List<GameQuestion> questions;
  final int lives; // 0 = بلا حدّ
  final Color accent;
  final bool boss;

  /// يبني جلسة جديدة لزر «حاول مرة أخرى».
  final PracticeConfig Function()? again;

  const PracticeConfig({
    required this.kind,
    required this.title,
    required this.questions,
    this.lessonIndex = 0,
    this.unitIndex = 0,
    this.lives = 0,
    this.accent = GC.teal,
    this.boss = false,
    this.again,
  });
}

const _praise = ['ممتاز!', 'برافو عليك!', 'شغل عالي!', 'إجابة ذكية!', 'كمّل كده يا بطل!', 'مظبوط تمامًا!'];
const _oops = ['مش مشكلة، بنتعلّم من الخطأ', 'قريب! راجع الحل', 'الخطأ بيعلّمنا', 'خلّينا نفهمها سوا'];
const int hintCost = 5;

class PracticeScreen extends StatefulWidget {
  final PracticeConfig config;
  const PracticeScreen({super.key, required this.config});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final store = GameStore.instance;
  final QController ctrl = QController();

  late final List<GameQuestion> queue = List<GameQuestion>.from(widget.config.questions);
  late final int planned = widget.config.questions.length;
  late int lives = widget.config.lives;
  final List<AnswerRecord> records = [];
  final Set<String> seen = {};
  final Set<String> requeued = {};

  int index = 0;
  int combo = 0;
  int maxCombo = 0;
  int correctCount = 0;
  bool locked = false;
  bool? lastOk;
  bool hintUsed = false;
  bool bossHit = false;
  bool finishing = false;
  int qKey = 0;
  int confetti = 0;
  int praiseIdx = 0;

  GameQuestion get q => queue[index];
  bool get hasLives => widget.config.lives > 0;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _check() {
    if (locked) return;
    final v = ctrl.check();
    if (v == null) return;
    if (v == Verdict.notSimplified) {
      Sfx.tap();
      return;
    }
    _resolve(v == Verdict.correct);
  }

  void _resolve(bool ok) {
    if (locked) return;
    final first = seen.add(q.spec);
    if (first) records.add(AnswerRecord(q.spec, q.lessonIndex, ok));
    setState(() {
      locked = true;
      lastOk = ok;
      praiseIdx = (praiseIdx + 1) % 6;
      if (ok) {
        combo++;
        correctCount++;
        if (combo > maxCombo) maxCombo = combo;
        if (combo == 3 || combo == 5 || combo == 8 || combo == 12) confetti++;
        if (widget.config.boss) {
          bossHit = true;
          Future<void>.delayed(const Duration(milliseconds: 600), () {
            if (mounted) setState(() => bossHit = false);
          });
        }
      } else {
        combo = 0;
        if (hasLives && lives > 0) lives--;
        if (requeued.add(q.spec)) queue.add(q);
      }
    });
    if (ok) {
      Sfx.correct();
    } else {
      Sfx.wrong();
    }
  }

  Future<void> _next() async {
    if (finishing) return;
    if (hasLives && lives <= 0) {
      await _finish(false);
      return;
    }
    if (index + 1 >= queue.length) {
      await _finish(true);
      return;
    }
    setState(() {
      index++;
      locked = false;
      lastOk = null;
      hintUsed = false;
      qKey++;
    });
    ctrl.update(ready: false);
  }

  Future<void> _finish(bool won) async {
    finishing = true;
    final cfg = widget.config;
    final summary = SessionSummary(
      kind: cfg.kind,
      lessonIndex: cfg.lessonIndex,
      unitIndex: cfg.unitIndex,
      records: records,
      maxCombo: maxCombo,
      won: won,
    );
    SessionOutcome outcome;
    try {
      outcome = await store.finishSession(summary);
    } catch (error) {
      debugPrint('Nuqta: could not save session result: $error');
      outcome = const SessionOutcome(saved: false);
    }
    if (!mounted) return;
    Sfx.win();
    Navigator.of(context).pushReplacement(gameRoute(ResultScreen(summary: summary, outcome: outcome, config: cfg)));
  }

  Future<void> _useHint() async {
    if (hintUsed || locked || q.hint.isEmpty) return;
    if (store.gems < hintCost) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تحتاج 5 جواهر لاستخدام التلميح. اجمع جواهر من الدروس!')));
      return;
    }
    await store.spendGems(hintCost);
    if (mounted) setState(() => hintUsed = true);
  }

  Future<bool> _confirmExit() async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('تخرج من التحدّي؟', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('لو خرجت دلوقتي هتفقد تقدّمك في هذه الجلسة.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('كمّل اللعب', style: TextStyle(fontWeight: FontWeight.w900))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('اخرج', style: TextStyle(color: GC.red, fontWeight: FontWeight.w900))),
        ],
      ),
    );
    return res ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    if (queue.isEmpty) {
      return Scaffold(
        backgroundColor: GC.bg,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Mascot(size: 120, mood: Mood.think, colorIndex: store.colorIndex, hatIndex: store.hatIndex),
                const SizedBox(height: 12),
                const Text('مفيش أسئلة متاحة دلوقتي. جرّب درسًا أو تحديًا آخر.', textAlign: TextAlign.center, style: TextStyle(color: GC.ink, fontWeight: FontWeight.w800, fontSize: 17)),
                const SizedBox(height: 18),
                ChunkyButton(label: 'رجوع', onTap: () => Navigator.of(context).pop()),
              ]),
            ),
          ),
        ),
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmExit() && mounted) nav.pop();
      },
      child: Scaffold(
        backgroundColor: GC.bg,
        body: SafeArea(
          child: Stack(children: [
            Column(children: [
              _header(cfg),
              if (cfg.boss) _bossBanner(cfg),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: SlideTransition(position: Tween<Offset>(begin: const Offset(.06, 0), end: Offset.zero).animate(anim), child: child)),
                    child: QuestionView(
                      key: ValueKey(qKey),
                      q: q,
                      ctrl: ctrl,
                      locked: locked,
                      hintUsed: hintUsed,
                      accent: cfg.accent,
                    ),
                  ),
                ),
              ),
              if (hintUsed && !locked) _hintBanner(),
              _bottom(),
            ]),
            Positioned.fill(child: Confetti(trigger: confetti, count: 50)),
          ]),
        ),
      ),
    );
  }

  Widget _header(PracticeConfig cfg) {
    final done = seen.length;
    final progress = ((index + (locked ? 1 : 0)) / queue.length).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 4),
      child: Row(children: [
        IconButton(
          onPressed: () async {
            final nav = Navigator.of(context);
            if (await _confirmExit() && mounted) nav.pop();
          },
          icon: const Icon(Icons.close_rounded, color: GC.muted, size: 28),
        ),
        Expanded(child: GameProgressBar(value: progress, color: cfg.accent, height: 15)),
        const SizedBox(width: 12),
        if (hasLives) HeartsRow(lives: lives, max: cfg.lives) else Text('${done.clamp(0, planned)}/$planned', style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w900)),
        if (combo >= 2) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: GC.paleOrange, borderRadius: BorderRadius.circular(14)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.local_fire_department_rounded, color: GC.orange, size: 18),
              Text('$combo', style: const TextStyle(color: GC.orange, fontWeight: FontWeight.w900)),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _bossBanner(PracticeConfig cfg) {
    final hp = (1 - correctCount / planned).clamp(0.0, 1.0).toDouble();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      decoration: BoxDecoration(color: GC.petrol, borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        BossMonster(world: cfg.unitIndex, size: 78, hit: bossHit, defeated: hp <= 0),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(cfg.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 4),
            const Text('كل إجابة صحيحة تضرب الزعيم!', style: TextStyle(color: Color(0xFFBFE3DE), fontSize: 12.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 9),
            GameProgressBar(value: hp, color: GC.red, height: 13, track: const Color(0x33FFFFFF)),
          ]),
        ),
      ]),
    );
  }

  Widget _hintBanner() => Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFFFF8DC), borderRadius: BorderRadius.circular(16), border: Border.all(color: GC.gold)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.lightbulb_rounded, color: Color(0xFFC98F00)),
          const SizedBox(width: 8),
          Expanded(child: Text(bidiMath(q.hint), style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w700, height: 1.5))),
        ]),
      );

  Widget _bottom() {
    if (!locked) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: const BoxDecoration(color: GC.paper, border: Border(top: BorderSide(color: GC.line))),
        child: Row(children: [
          if (q.hint.isNotEmpty && !hintUsed)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: GestureDetector(
                onTap: _useHint,
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: const Color(0xFFFFF8DC), borderRadius: BorderRadius.circular(18), border: Border.all(color: GC.gold, width: 2)),
                  child: Row(children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFFC98F00)),
                    const SizedBox(width: 4),
                    Text('$hintCost', style: const TextStyle(color: Color(0xFFC98F00), fontWeight: FontWeight.w900)),
                    const Icon(Icons.diamond_rounded, color: GC.blue, size: 16),
                  ]),
                ),
              ),
            ),
          Expanded(
            child: AnimatedBuilder(
              animation: ctrl,
              builder: (context, _) => ChunkyButton(label: 'تحقّق', onTap: ctrl.ready ? _check : null, color: widget.config.accent, textColor: Colors.white),
            ),
          ),
        ]),
      );
    }
    final ok = lastOk ?? false;
    final color = ok ? GC.green : GC.red;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(color: ok ? GC.paleGreen : GC.paleRed, border: Border(top: BorderSide(color: color, width: 2))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(width: 52, height: 52, child: Mascot(size: 52, mood: ok ? Mood.cheer : Mood.sad, colorIndex: store.colorIndex, hatIndex: store.hatIndex)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(ok ? _praise[praiseIdx] : _oops[praiseIdx % _oops.length], style: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w900)),
          ),
          if (ok && combo >= 3) Text('🔥 سلسلة $combo', style: const TextStyle(color: GC.orange, fontWeight: FontWeight.w900)),
        ]),
        if (!ok) ...[
          const SizedBox(height: 8),
          Text('الإجابة الصحيحة:', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
          const SizedBox(height: 2),
          Text(bidiMath(q.correctText), style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w900, fontSize: 16, height: 1.5)),
        ],
        if (q.explanation.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(bidiMath(q.explanation), style: const TextStyle(color: GC.ink, fontSize: 14.5, height: 1.6)),
        ],
        const SizedBox(height: 12),
        ChunkyButton(label: ok ? 'كمّل' : 'فهمت', onTap: _next, color: color, textColor: Colors.white),
      ]),
    );
  }
}
