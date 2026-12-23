import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../core/game_store.dart';
import '../core/session.dart';
import '../core/model.dart';
import '../core/question_source.dart';
import 'fx.dart';
import 'practice_screen.dart';
import '../core/answer_checker.dart';
import 'question_views.dart';
import 'result_screen.dart';

/// سباق الدقيقة: أجب أكبر عدد من الأسئلة السريعة قبل انتهاء الوقت.
class ArcadeScreen extends StatefulWidget {
  final QuestionSource source;
  const ArcadeScreen({super.key, this.source = const BankQuestionSource()});

  @override
  State<ArcadeScreen> createState() => _ArcadeScreenState();
}

class _ArcadeScreenState extends State<ArcadeScreen> {
  static const double startTime = 60;
  final store = GameStore.instance;
  final QController ctrl = QController();
  final Random random = Random();
  final List<AnswerRecord> records = [];
  late final List<int> pool = store.playedLessons.isEmpty ? [0] : store.playedLessons;

  Timer? timer;
  bool started = false;
  bool ended = false;
  bool locked = false;
  double timeLeft = startTime;
  int score = 0;
  int combo = 0;
  int maxCombo = 0;
  int qKey = 0;
  int confetti = 0;
  String flash = '';
  late GameQuestion q = widget.source.arcadeQuestion(random, pool);

  @override
  void dispose() {
    timer?.cancel();
    ctrl.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => started = true);
    timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) return;
      setState(() => timeLeft -= .1);
      if (timeLeft <= 0) {
        t.cancel();
        _end();
      }
    });
  }

  void _answer(Verdict v) {
    if (locked || ended) return;
    final ok = v == Verdict.correct;
    records.add(AnswerRecord(q.spec, q.lessonIndex, ok));
    setState(() {
      locked = true;
      if (ok) {
        combo++;
        if (combo > maxCombo) maxCombo = combo;
        score += combo >= 5 ? 2 : 1;
        timeLeft = min(startTime, timeLeft + 1);
        flash = combo >= 5 ? '+2 🔥' : '+1';
        if (combo == 5 || combo == 10) confetti++;
      } else {
        combo = 0;
        timeLeft -= 4;
        flash = '-4 ثواني';
      }
    });
    if (ok) {
      Sfx.correct();
    } else {
      Sfx.wrong();
    }
    Future<void>.delayed(Duration(milliseconds: ok ? 380 : 1100), () {
      if (!mounted || ended) return;
      setState(() {
        q = widget.source.arcadeQuestion(random, pool);
        locked = false;
        flash = '';
        qKey++;
      });
    });
  }

  Future<void> _end() async {
    if (ended) return;
    ended = true;
    timer?.cancel();
    final summary = SessionSummary(kind: SessionKind.arcade, records: records, maxCombo: maxCombo, arcadeScore: score);
    SessionOutcome outcome;
    try {
      outcome = await store.finishSession(summary);
    } catch (error) {
      debugPrint('Nuqta: could not save session result: $error');
      outcome = const SessionOutcome(saved: false);
    }
    if (!mounted) return;
    Sfx.win();
    const cfg = PracticeConfig(kind: SessionKind.arcade, title: 'سباق الدقيقة', questions: [], accent: GC.blue);
    Navigator.of(context).pushReplacement(gameRoute(ResultScreen(summary: summary, outcome: outcome, config: cfg, retry: () => const ArcadeScreen())));
  }

  @override
  Widget build(BuildContext context) {
    if (!started) return _intro();
    final low = timeLeft < 10;
    final barColor = low ? GC.red : GC.blue;
    return Scaffold(
      backgroundColor: GC.bg,
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
              child: Row(children: [
                IconButton(
                  onPressed: () {
                    timer?.cancel();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded, color: GC.muted, size: 28),
                ),
                Expanded(child: GameProgressBar(value: (timeLeft / startTime).clamp(0.0, 1.0).toDouble(), color: barColor, height: 16)),
                const SizedBox(width: 10),
                Text('${max(0, timeLeft).ceil()}', style: TextStyle(color: barColor, fontWeight: FontWeight.w900, fontSize: 22)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                StatPill(icon: Icons.emoji_events_rounded, text: '$score', color: GC.gold),
                const SizedBox(width: 8),
                if (combo >= 2) StatPill(icon: Icons.local_fire_department_rounded, text: '$combo', color: GC.orange),
                const Spacer(),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: flash.isEmpty ? 0 : 1,
                  child: Text(flash, style: TextStyle(color: flash.startsWith('-') ? GC.red : GC.green, fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              ]),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: QuestionView(key: ValueKey(qKey), q: q, ctrl: ctrl, locked: locked, hintUsed: false, instant: true, onInstant: _answer, accent: GC.blue),
              ),
            ),
          ]),
          Positioned.fill(child: Confetti(trigger: confetti, count: 40)),
        ]),
      ),
    );
  }

  Widget _intro() => Scaffold(
        backgroundColor: GC.bg,
        body: SafeArea(
          child: Column(children: [
            Align(alignment: AlignmentDirectional.centerStart, child: IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded, color: GC.muted, size: 28))),
            Expanded(
              child: ListView(padding: const EdgeInsets.all(24), children: [
                Center(child: Mascot(size: 140, mood: Mood.cheer, colorIndex: store.colorIndex, hatIndex: store.hatIndex)),
                const SizedBox(height: 10),
                const Text('سباق الدقيقة ⏱️', textAlign: TextAlign.center, style: TextStyle(color: GC.petrol, fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text('أفضل رقم لك: ${store.arcadeBest}', textAlign: TextAlign.center, style: const TextStyle(color: GC.orange, fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 20),
                for (final t in const ['معاك 60 ثانية: أجب أكبر عدد من الأسئلة السريعة.', 'كل إجابة صحيحة = نقطة (ونقطتين لو سلسلتك 5 أو أكتر) وبتزوّد ثانية.', 'الإجابة الغلط بتخصم 4 ثواني وتقطع السلسلة.', 'الأسئلة من الدروس اللي لعبتها.'])
                  Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(16), border: Border.all(color: GC.line)),
                    child: Row(children: [
                      const Icon(Icons.bolt_rounded, color: GC.orange),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w700, height: 1.5))),
                    ]),
                  ),
              ]),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 18), child: ChunkyButton(label: 'ابدأ السباق!', onTap: _start, icon: Icons.play_arrow_rounded)),
          ]),
        ),
      );
}
