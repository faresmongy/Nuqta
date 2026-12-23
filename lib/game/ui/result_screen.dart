import 'package:flutter/material.dart';

import '../core/game_store.dart';
import '../core/session.dart';
import 'fx.dart';
import 'practice_screen.dart';

class ResultScreen extends StatefulWidget {
  final SessionSummary summary;
  final SessionOutcome outcome;
  final PracticeConfig config;
  final Widget Function()? retry;
  const ResultScreen({super.key, required this.summary, required this.outcome, required this.config, this.retry});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final store = GameStore.instance;
  int confetti = 0;

  bool get won => widget.summary.won;

  @override
  void initState() {
    super.initState();
    if (won) {
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => confetti = 1);
      });
    }
  }

  String get headline {
    final o = widget.outcome;
    switch (widget.summary.kind) {
      case SessionKind.lesson:
        if (!won) return 'القلوب خلصت… بس هتنجح!';
        if (o.stars >= 3) return 'أداء أسطوري! 3 نجوم';
        if (o.stars == 2) return 'أحسنت! اجتزت الدرس';
        if (o.stars == 1) return 'اجتزت الدرس! جرّب تاخد نجوم أكتر';
        return 'محتاج تدريب أكتر، حاول تاني';
      case SessionKind.boss:
        return won ? 'هزمت الزعيم! 🎉' : 'الزعيم كسب الجولة دي';
      case SessionKind.daily:
        return 'خلّصت تحدّي اليوم!';
      case SessionKind.arcade:
        return 'انتهى الوقت!';
      case SessionKind.review:
        return 'تدريب ممتاز!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    final o = widget.outcome;
    final cfg = widget.config;
    final showStars = s.kind == SessionKind.lesson;
    final Widget Function()? retryBuilder = widget.retry ?? (cfg.again != null ? () => PracticeScreen(config: cfg.again!()) : null);
    return Scaffold(
      backgroundColor: GC.bg,
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                children: [
                  Center(child: Mascot(size: 130, mood: won ? Mood.cheer : Mood.sad, colorIndex: store.colorIndex, hatIndex: store.hatIndex)),
                  const SizedBox(height: 8),
                  Text(headline, textAlign: TextAlign.center, style: const TextStyle(color: GC.petrol, fontSize: 24, fontWeight: FontWeight.w900, height: 1.4)),
                  const SizedBox(height: 4),
                  Text(cfg.title, textAlign: TextAlign.center, style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w700)),
                  if (showStars) ...[
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => _PopStar(delay: 300 + i * 350, filled: i < o.stars))),
                  ],
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(child: _Reward(icon: Icons.bolt_rounded, color: GC.orange, label: 'خبرة', value: o.xp, prefix: '+')),
                    const SizedBox(width: 10),
                    Expanded(child: _Reward(icon: Icons.diamond_rounded, color: GC.blue, label: 'جواهر', value: o.gems, prefix: '+')),
                    const SizedBox(width: 10),
                    Expanded(
                      child: s.kind == SessionKind.arcade
                          ? _Reward(icon: Icons.speed_rounded, color: GC.green, label: 'نقاطك', value: s.arcadeScore)
                          : _Reward(icon: Icons.check_circle_rounded, color: GC.green, label: 'صح من ${s.total}', value: s.correct),
                    ),
                  ]),
                  if (!o.saved) _banner('⚠️', 'تعذّر حفظ نتيجة الجلسة على الجهاز، فمكافآت هذه الجلسة مش محفوظة.', GC.red),
                  if (o.newArcadeRecord) _banner('🏅', 'رقم قياسي جديد في سباق الدقيقة!', GC.gold),
                  if (o.leveledUp) _banner('🎖️', 'ارتقيت إلى المستوى ${o.newLevel}: ${store.title}', GC.orange),
                  if (o.streakIncreased && o.streak > 1) _banner('🔥', 'سلسلتك ${o.streak} أيام متتالية!', GC.orange),
                  if (o.firstClear && s.kind == SessionKind.lesson) _banner('🗺️', 'فتحت الدرس التالي في الخريطة', GC.teal),
                  if (o.newBadges.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('شارات جديدة', style: TextStyle(color: GC.petrol, fontWeight: FontWeight.w900, fontSize: 17)),
                    const SizedBox(height: 8),
                    ...o.newBadges.map((b) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: GC.gold, width: 2)),
                          child: Row(children: [
                            Text(b.emoji, style: const TextStyle(fontSize: 32)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(b.title, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w900, fontSize: 16)),
                                Text(b.description, style: const TextStyle(color: GC.muted, fontSize: 13)),
                              ]),
                            ),
                          ]),
                        )),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              decoration: const BoxDecoration(color: GC.paper, border: Border(top: BorderSide(color: GC.line))),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ChunkyButton(label: 'كمّل', onTap: () => Navigator.of(context).popUntil((r) => r.isFirst), color: GC.orange),
                if (retryBuilder != null) ...[
                  const SizedBox(height: 8),
                  ChunkyButton(
                    label: won ? 'العب مرة أخرى' : 'حاول مرة أخرى',
                    height: 46,
                    fontSize: 15,
                    color: GC.mint,
                    textColor: GC.teal,
                    onTap: () => Navigator.of(context).pushReplacement(gameRoute(retryBuilder())),
                  ),
                ],
              ]),
            ),
          ]),
          Positioned.fill(child: Confetti(trigger: confetti, count: 90)),
        ]),
      ),
    );
  }

  Widget _banner(String emoji, String text, Color color) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withValues(alpha: .5))),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w900, height: 1.4))),
        ]),
      );
}

class _Reward extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final String prefix;
  const _Reward({required this.icon, required this.color, required this.label, required this.value, this.prefix = ''});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(20), border: Border.all(color: GC.line), boxShadow: const [BoxShadow(color: GC.line, offset: Offset(0, 3))]),
        child: Column(children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text('$prefix$v', style: const TextStyle(color: GC.ink, fontSize: 24, fontWeight: FontWeight.w900)),
          ),
          Text(label, style: const TextStyle(color: GC.muted, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      );
}

class _PopStar extends StatefulWidget {
  final int delay;
  final bool filled;
  const _PopStar({required this.delay, required this.filled});

  @override
  State<_PopStar> createState() => _PopStarState();
}

class _PopStarState extends State<_PopStar> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        c.forward();
        if (widget.filled) Sfx.correct();
      }
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
        scale: CurvedAnimation(parent: c, curve: Curves.elasticOut),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Icon(widget.filled ? Icons.star_rounded : Icons.star_outline_rounded, size: 62, color: widget.filled ? GC.gold : const Color(0xFFC9D3D0)),
        ),
      );
}
