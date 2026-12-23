import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../../data/curriculum.dart';
import '../../utils/bidi.dart';
import '../core/game_store.dart';
import 'fx.dart';
import 'launchers.dart';

class AdventureScreen extends StatelessWidget {
  const AdventureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = GameStore.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([store, store.progress]),
      builder: (context, _) {
        final next = store.nextLessonIndex;
        final allDone = store.progress.completedLessons >= totalLessons;
        return Scaffold(
          backgroundColor: GC.bg,
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 30),
              children: [
                _Header(store: store),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: _ContinueCard(
                    title: allDone ? 'أتممت كل الدروس! 🎓' : allLessons[next].title,
                    subtitle: allDone ? 'كرّر الألعاب والزعماء لتثبيت المعلومة' : 'الدرس التالي في رحلتك',
                    onTap: () => allDone ? null : showLessonSheet(context, next),
                    color: GC.world(unitOfLesson(next)),
                  ),
                ),
                for (var u = 0; u < curriculum.length; u++) ...[
                  _WorldHeader(unit: u, store: store),
                  _WorldPath(unit: u, store: store),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final GameStore store;
  const _Header({required this.store});

  @override
  Widget build(BuildContext context) {
    final name = store.name.isEmpty ? 'يا بطل' : store.name;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(children: [
        Row(children: [
          Mascot(size: 64, mood: Mood.happy, colorIndex: store.colorIndex, hatIndex: store.hatIndex),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('أهلًا $name 👋', style: const TextStyle(color: GC.petrol, fontSize: 20, fontWeight: FontWeight.w900)),
              Text('المستوى ${store.level} • ${store.title}', style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          StatPill(icon: Icons.local_fire_department_rounded, text: '${store.streak}', color: GC.orange),
          const SizedBox(width: 8),
          StatPill(icon: Icons.diamond_rounded, text: '${store.gems}', color: GC.blue),
          const SizedBox(width: 8),
          StatPill(icon: Icons.star_rounded, text: '${store.progress.totalStars}', color: GC.gold),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: GameProgressBar(value: store.levelProgress, color: GC.orange, height: 12)),
          const SizedBox(width: 10),
          Text('${store.xpIntoLevel}/${store.xpSpan} خبرة', style: const TextStyle(color: GC.muted, fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
      ]),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color color;
  const _ContinueCard({required this.title, required this.subtitle, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: GC.shade(color, .16), offset: const Offset(0, 5))]),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(subtitle, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800, fontSize: 12.5)),
                const SizedBox(height: 3),
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 19)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Text('ابدأ', style: TextStyle(color: GC.shade(color, .06), fontWeight: FontWeight.w900, fontSize: 16)),
            ),
          ]),
        ),
      );
}

class _WorldHeader extends StatelessWidget {
  final int unit;
  final GameStore store;
  const _WorldHeader({required this.unit, required this.store});

  @override
  Widget build(BuildContext context) {
    final u = curriculum[unit];
    final off = store.unitOffset(unit);
    var done = 0;
    for (var i = 0; i < u.lessons.length; i++) {
      if (store.progress.starsForLesson(off + i) >= 1) done++;
    }
    final color = GC.world(unit);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, GC.shade(color, .1)], begin: Alignment.topRight, end: Alignment.bottomLeft),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: GC.shade(color, .18), offset: const Offset(0, 5))],
      ),
      child: Row(children: [
        Text(u.icon, style: const TextStyle(fontSize: 38)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('العالم ${unit + 1}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12)),
            Text(u.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 19)),
            const SizedBox(height: 6),
            GameProgressBar(value: done / u.lessons.length, color: Colors.white, height: 9, track: const Color(0x44FFFFFF)),
          ]),
        ),
        const SizedBox(width: 10),
        Text('$done/${u.lessons.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
      ]),
    );
  }
}

enum _NodeState { locked, current, done }

class _WorldPath extends StatelessWidget {
  final int unit;
  final GameStore store;
  const _WorldPath({required this.unit, required this.store});

  static const double spacing = 126;
  static const fractions = [.5, .76, .5, .24];

  @override
  Widget build(BuildContext context) {
    final u = curriculum[unit];
    final off = store.unitOffset(unit);
    final count = u.lessons.length + 1; // + الزعيم
    final color = GC.world(unit);
    final next = store.nextLessonIndex;
    final allDone = store.progress.completedLessons >= totalLessons;

    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = count * spacing + 20;
      final pts = List.generate(count, (i) => Offset(w * fractions[i % fractions.length], 52 + i * spacing));
      final children = <Widget>[
        Positioned.fill(child: CustomPaint(painter: _PathPainter(pts, color))),
      ];
      for (var i = 0; i < u.lessons.length; i++) {
        final li = off + i;
        final stars = store.progress.starsForLesson(li);
        final unlocked = store.isLessonUnlocked(li);
        final st = stars >= 1 ? _NodeState.done : (unlocked ? _NodeState.current : _NodeState.locked);
        final p = pts[i];
        children.add(Positioned(
          left: p.dx - 62,
          top: p.dy - 40,
          width: 124,
          child: _LessonNode(
            emoji: u.lessons[i].icon,
            title: u.lessons[i].title,
            state: st,
            stars: stars,
            color: color,
            mastery: store.attempts[li] > 0 ? store.mastery[li] : null,
            onTap: () => showLessonSheet(context, li),
          ),
        ));
        if (!allDone && li == next && st == _NodeState.current) {
          final left = p.dx >= w * .5;
          children.add(Positioned(
            left: left ? p.dx - 40 - 64 : p.dx + 40,
            top: p.dy - 38,
            child: IgnorePointer(child: Mascot(size: 62, mood: Mood.happy, colorIndex: store.colorIndex, hatIndex: store.hatIndex)),
          ));
        }
      }
      final bp = pts.last;
      final bossOpen = store.isBossUnlocked(unit);
      final bossDone = store.bossesDefeated.contains(unit);
      children.add(Positioned(
        left: bp.dx - 62,
        top: bp.dy - 52,
        width: 124,
        child: GestureDetector(
          onTap: () => showBossSheet(context, unit),
          child: Column(children: [
            Opacity(opacity: bossOpen ? 1 : .45, child: BossMonster(world: unit, size: 96, defeated: bossDone)),
            Text(bossDone ? 'هُزم الزعيم ✅' : (bossOpen ? 'معركة الزعيم!' : 'زعيم الوحدة 🔒'), style: TextStyle(color: bossOpen ? GC.ink : GC.muted, fontWeight: FontWeight.w900, fontSize: 13)),
          ]),
        ),
      ));
      return SizedBox(height: h, child: Stack(children: children));
    });
  }
}

class _PathPainter extends CustomPainter {
  final List<Offset> pts;
  final Color color;
  _PathPainter(this.pts, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      path.cubicTo(a.dx, a.dy + (b.dy - a.dy) * .55, b.dx, b.dy - (b.dy - a.dy) * .55, b.dx, b.dy);
    }
    final paint = Paint()
      ..color = color.withValues(alpha: .28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + 14, m.length)), paint);
        d += 28;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => old.color != color || old.pts.length != pts.length;
}

class _LessonNode extends StatefulWidget {
  final String emoji;
  final String title;
  final _NodeState state;
  final int stars;
  final Color color;
  final double? mastery;
  final VoidCallback onTap;
  const _LessonNode({required this.emoji, required this.title, required this.state, required this.stars, required this.color, required this.mastery, required this.onTap});

  @override
  State<_LessonNode> createState() => _LessonNodeState();
}

class _LessonNodeState extends State<_LessonNode> with SingleTickerProviderStateMixin {
  // يُنشأ في initState لا في أول استخدام، حتى لا يُنشأ داخل dispose بعد أن
  // يصبح العنصر غير نشط فيرمي Flutter استثناء.
  late final AnimationController pulse;

  @override
  void initState() {
    super.initState();
    pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat(reverse: true);
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.state == _NodeState.locked;
    final current = widget.state == _NodeState.current;
    final base = locked ? const Color(0xFFC9D3D0) : (current ? GC.orange : widget.color);
    return GestureDetector(
      onTap: widget.onTap,
      child: Column(children: [
        SizedBox(
          width: 92,
          height: 84,
          child: Stack(alignment: Alignment.center, children: [
            if (current)
              AnimatedBuilder(
                animation: pulse,
                builder: (context, _) => Container(
                  width: 78 + pulse.value * 14,
                  height: 78 + pulse.value * 14,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: GC.orange.withValues(alpha: .22 - pulse.value * .12)),
                ),
              ),
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: base,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [BoxShadow(color: GC.shade(base, .18), offset: const Offset(0, 6))],
              ),
              child: locked ? const Icon(Icons.lock_rounded, color: Colors.white, size: 30) : Text(widget.emoji, style: const TextStyle(fontSize: 31)),
            ),
          ]),
        ),
        if (widget.state == _NodeState.done) StarsRow(value: widget.stars, size: 17) else const SizedBox(height: 17),
        Text(bidiMath(widget.title), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(color: locked ? GC.muted : GC.ink, fontWeight: FontWeight.w800, fontSize: 12.5, height: 1.25)),
      ]),
    );
  }
}

// ───────────────────────── نوافذ البدء ─────────────────────────

void showLessonSheet(BuildContext context, int li) {
  final store = GameStore.instance;
  final lesson = allLessons[li];
  final unlocked = store.isLessonUnlocked(li);
  final stars = store.progress.starsForLesson(li);
  final color = GC.world(unitOfLesson(li));
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
      decoration: const BoxDecoration(color: GC.paper, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 46, height: 5, decoration: BoxDecoration(color: GC.line, borderRadius: BorderRadius.circular(5)))),
            const SizedBox(height: 16),
            Row(children: [
              Container(width: 58, height: 58, alignment: Alignment.center, decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)), child: Text(lesson.icon, style: const TextStyle(fontSize: 30))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('الدرس ${lesson.id}', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 12.5)),
                  Text(lesson.title, style: const TextStyle(color: GC.ink, fontSize: 21, fontWeight: FontWeight.w900)),
                ]),
              ),
              if (stars > 0) StarsRow(value: stars, size: 22),
            ]),
            const SizedBox(height: 14),
            ...lesson.objectives.map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.check_circle_rounded, color: color, size: 19),
                    const SizedBox(width: 8),
                    Expanded(child: Text(bidiMath(o), style: const TextStyle(color: GC.ink, height: 1.45, fontWeight: FontWeight.w600))),
                  ]),
                )),
            if (store.attempts[li] > 0) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Text('إتقانك للدرس', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(width: 10),
                Expanded(child: GameProgressBar(value: store.mastery[li], color: GC.green, height: 11)),
                const SizedBox(width: 8),
                Text('${(store.mastery[li] * 100).round()}%', style: const TextStyle(color: GC.green, fontWeight: FontWeight.w900)),
              ]),
            ],
            const SizedBox(height: 18),
            if (!unlocked)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: GC.mint, borderRadius: BorderRadius.circular(16)),
                child: const Row(children: [
                  Icon(Icons.lock_rounded, color: GC.muted),
                  SizedBox(width: 10),
                  Expanded(child: Text('أنهِ الدرس السابق أولًا بنجمة واحدة على الأقل لتفتح هذا الدرس.', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w800, height: 1.5))),
                ]),
              )
            else ...[
              ChunkyButton(
                label: stars == 0 ? 'ابدأ المغامرة' : 'العب التحدّي',
                icon: Icons.rocket_launch_rounded,
                onTap: () {
                  Navigator.of(ctx).pop();
                  if (stars == 0) {
                    openLessonIntro(context, li);
                  } else {
                    openPractice(context, lessonConfig(li));
                  }
                },
              ),
              if (stars > 0) ...[
                const SizedBox(height: 8),
                ChunkyButton(
                  label: 'راجع الشرح التفاعلي',
                  height: 46,
                  fontSize: 15,
                  color: GC.mint,
                  textColor: GC.teal,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    openLessonIntro(context, li, reviewOnly: true);
                  },
                ),
              ],
            ],
          ]),
        ),
      ),
    ),
  );
}

void showBossSheet(BuildContext context, int unit) {
  final store = GameStore.instance;
  final open = store.isBossUnlocked(unit);
  final done = store.bossesDefeated.contains(unit);
  final u = curriculum[unit];
  final off = store.unitOffset(unit);
  var cleared = 0;
  for (var i = 0; i < u.lessons.length; i++) {
    if (store.progress.starsForLesson(off + i) >= 1) cleared++;
  }
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
      decoration: const BoxDecoration(color: GC.paper, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 46, height: 5, decoration: BoxDecoration(color: GC.line, borderRadius: BorderRadius.circular(5)))),
          const SizedBox(height: 10),
          BossMonster(world: unit, size: 120, defeated: done),
          Text('زعيم ${u.title}', textAlign: TextAlign.center, style: const TextStyle(color: GC.ink, fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(open ? '12 سؤالًا من كل دروس الوحدة، ومعاك 3 قلوب فقط. كل إجابة صحيحة تضرب الزعيم!' : 'أنهِ كل دروس هذه الوحدة أولًا ($cleared/${u.lessons.length}) لتواجه الزعيم.', textAlign: TextAlign.center, style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w700, height: 1.6)),
          const SizedBox(height: 16),
          ChunkyButton(
            label: done ? 'العب المعركة مرة أخرى' : 'واجه الزعيم!',
            icon: Icons.sports_martial_arts_rounded,
            color: GC.red,
            textColor: Colors.white,
            onTap: open
                ? () {
                    Navigator.of(ctx).pop();
                    openPractice(context, bossConfig(unit));
                  }
                : null,
          ),
        ]),
      ),
    ),
  );
}
