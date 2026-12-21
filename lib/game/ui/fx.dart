import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/shop.dart';

/// ألوان اللعبة.
class GC {
  static const bg = Color(0xFFF4F8F6);
  static const paper = Color(0xFFFFFFFF);
  static const petrol = Color(0xFF073F42);
  static const teal = Color(0xFF168A80);
  static const orange = Color(0xFFFF8A45);
  static const ink = Color(0xFF173C3A);
  static const muted = Color(0xFF758A87);
  static const line = Color(0xFFE4ECE8);
  static const mint = Color(0xFFE6F4F0);
  static const paleOrange = Color(0xFFFFF0E6);
  static const gold = Color(0xFFFFC53D);
  static const red = Color(0xFFE5484D);
  static const paleRed = Color(0xFFFDECEC);
  static const green = Color(0xFF2EA66B);
  static const paleGreen = Color(0xFFE5F6EC);
  static const blue = Color(0xFF3F7FB0);

  static const List<Color> worlds = [Color(0xFF168A80), Color(0xFFE0802F), Color(0xFF3F7FB0), Color(0xFF8A5FB0)];
  static Color world(int i) => worlds[i.clamp(0, worlds.length - 1).toInt()];

  static Color shade(Color c, [double amount = .16]) {
    final h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  static Color tint(Color c, [double amount = .16]) {
    final h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness + amount).clamp(0.0, 1.0)).toColor();
  }
}

/// مؤثرات حسية (اهتزاز خفيف) بدل الصوت حتى لا نحتاج مكتبات إضافية.
class Sfx {
  static void tap() => HapticFeedback.selectionClick();
  static void correct() => HapticFeedback.lightImpact();
  static void wrong() => HapticFeedback.heavyImpact();
  static void win() => HapticFeedback.mediumImpact();
}

Route<T> gameRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, animation, __) => page,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (_, animation, __, child) {
        final eased = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: eased,
          child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, .04), end: Offset.zero).animate(eased), child: child),
        );
      },
    );

// ───────────────────────── زر ثلاثي الأبعاد ─────────────────────────

class ChunkyButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color? textColor;
  final IconData? icon;
  final bool expanded;
  final double height;
  final double fontSize;

  const ChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = GC.orange,
    this.textColor,
    this.icon,
    this.expanded = true,
    this.height = 54,
    this.fontSize = 17,
  });

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final base = enabled ? widget.color : const Color(0xFFD5DEDB);
    final fg = enabled ? (widget.textColor ?? (widget.color == GC.orange ? GC.petrol : Colors.white)) : const Color(0xFF9AA9A6);
    final depth = pressed && enabled ? 1.0 : 5.0;
    final btn = GestureDetector(
      onTapDown: enabled ? (_) => setState(() => pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => pressed = false) : null,
      onTapUp: enabled ? (_) => setState(() => pressed = false) : null,
      onTap: enabled
          ? () {
              Sfx.tap();
              widget.onTap!();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        height: widget.height,
        margin: EdgeInsets.only(top: 5 - depth, bottom: depth - 1 < 0 ? 0 : 0),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: GC.shade(base, .18), offset: Offset(0, depth))],
        ),
        child: Row(
          mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[Icon(widget.icon, color: fg, size: widget.fontSize + 4), const SizedBox(width: 8)],
            Flexible(
              child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontSize: widget.fontSize, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
    return widget.expanded ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

// ───────────────────────── شرائط ومؤشرات ─────────────────────────

class GameProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  final Color? track;
  const GameProgressBar({super.key, required this.value, this.color = GC.orange, this.height = 14, this.track});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: Stack(children: [
            Container(height: height, color: track ?? GC.line),
            FractionallySizedBox(
              widthFactor: v,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [GC.tint(color, .08), color]),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(height: height * .28, margin: EdgeInsets.symmetric(horizontal: height * .4, vertical: height * .16), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .35), borderRadius: BorderRadius.circular(8))),
                ),
              ),
            ),
          ]),
        ),
      );
}

class HeartsRow extends StatelessWidget {
  final int lives;
  final int max;
  const HeartsRow({super.key, required this.lives, required this.max});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          max,
          (i) => AnimatedScale(
            duration: const Duration(milliseconds: 250),
            scale: i < lives ? 1 : .8,
            child: Icon(i < lives ? Icons.favorite_rounded : Icons.heart_broken_rounded, size: 24, color: i < lives ? GC.red : const Color(0xFFC9D3D0)),
          ),
        ),
      );
}

class StatPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const StatPill({super.key, required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(20), border: Border.all(color: GC.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: GC.ink, fontWeight: FontWeight.w900, fontSize: 14)),
        ]),
      );
}

class StarsRow extends StatelessWidget {
  final int value;
  final double size;
  const StarsRow({super.key, required this.value, this.size = 18});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) => Icon(i < value ? Icons.star_rounded : Icons.star_outline_rounded, size: size, color: i < value ? GC.gold : const Color(0xFFC9D3D0))),
      );
}

// ───────────────────────── نُقطة: الشخصية ─────────────────────────

enum Mood { happy, cheer, sad, think }

class Mascot extends StatefulWidget {
  final double size;
  final Mood mood;
  final int colorIndex;
  final int hatIndex;
  const Mascot({super.key, this.size = 100, this.mood = Mood.happy, this.colorIndex = 0, this.hatIndex = 0});

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (context, _) {
          final t = c.value;
          final bob = math.sin(t * 2 * math.pi) * widget.size * .035;
          final blink = (t > .92 && t < .97) ? .1 : 1.0;
          final jump = widget.mood == Mood.cheer ? (math.sin(t * 4 * math.pi).abs() * widget.size * .08) : 0.0;
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Transform.translate(
              offset: Offset(0, bob - jump),
              child: CustomPaint(painter: _MascotPainter(mood: widget.mood, color: Color(mascotColors[widget.colorIndex.clamp(0, mascotColors.length - 1).toInt()]), hat: widget.hatIndex, blink: blink, t: t)),
            ),
          );
        },
      );
}

class _MascotPainter extends CustomPainter {
  final Mood mood;
  final Color color;
  final int hat;
  final double blink;
  final double t;
  _MascotPainter({required this.mood, required this.color, required this.hat, required this.blink, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s * .5, s * .58);
    final r = s * .34;

    // ظل
    canvas.drawOval(Rect.fromCenter(center: Offset(s * .5, s * .95), width: r * 1.5, height: s * .07), Paint()..color = Colors.black.withValues(alpha: .1));

    // هالة
    canvas.drawCircle(c, r * 1.12, Paint()..color = color.withValues(alpha: .22)..maskFilter = MaskFilter.blur(BlurStyle.normal, s * .06));

    // الجسم
    final body = Paint()
      ..shader = RadialGradient(center: const Alignment(-.4, -.5), radius: 1.05, colors: [GC.tint(color, .22), color, GC.shade(color, .1)], stops: const [0, .6, 1]).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, body);
    canvas.drawCircle(c.translate(-r * .38, -r * .45), r * .16, Paint()..color = Colors.white.withValues(alpha: .35));

    // الخدود
    final blush = Paint()..color = const Color(0xFFFF8FA3).withValues(alpha: .45);
    canvas.drawOval(Rect.fromCenter(center: c.translate(-r * .62, r * .22), width: r * .3, height: r * .18), blush);
    canvas.drawOval(Rect.fromCenter(center: c.translate(r * .62, r * .22), width: r * .3, height: r * .18), blush);

    // العينان
    final eyeY = c.dy - r * .1;
    for (final dx in [-r * .36, r * .36]) {
      final e = Offset(c.dx + dx, eyeY);
      if (mood == Mood.cheer) {
        final p = Paint()..color = GC.petrol..style = PaintingStyle.stroke..strokeWidth = s * .03..strokeCap = StrokeCap.round;
        final path = Path()..moveTo(e.dx - r * .12, e.dy + r * .04)..quadraticBezierTo(e.dx, e.dy - r * .16, e.dx + r * .12, e.dy + r * .04);
        canvas.drawPath(path, p);
      } else {
        canvas.drawOval(Rect.fromCenter(center: e, width: r * .3, height: r * .36 * blink), Paint()..color = Colors.white);
        final look = mood == Mood.think ? Offset(r * .05, -r * .06) : (mood == Mood.sad ? Offset(0, r * .06) : Offset.zero);
        canvas.drawOval(Rect.fromCenter(center: e + look, width: r * .15, height: r * .2 * blink), Paint()..color = GC.petrol);
        if (blink > .5) canvas.drawCircle(e + look + Offset(-r * .03, -r * .05), r * .03, Paint()..color = Colors.white);
      }
    }
    if (mood == Mood.think) {
      final p = Paint()..color = GC.petrol..style = PaintingStyle.stroke..strokeWidth = s * .022..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(c.dx + r * .22, eyeY - r * .3), Offset(c.dx + r * .5, eyeY - r * .36), p);
    }

    // الفم
    final mouth = Paint()..color = GC.petrol..style = PaintingStyle.stroke..strokeWidth = s * .03..strokeCap = StrokeCap.round;
    final my = c.dy + r * .3;
    switch (mood) {
      case Mood.happy:
        canvas.drawPath(Path()..moveTo(c.dx - r * .2, my)..quadraticBezierTo(c.dx, my + r * .26, c.dx + r * .2, my), mouth);
      case Mood.cheer:
        final m = Path()..moveTo(c.dx - r * .26, my - r * .04)..quadraticBezierTo(c.dx, my + r * .5, c.dx + r * .26, my - r * .04)..close();
        canvas.drawPath(m, Paint()..color = GC.petrol);
        canvas.drawOval(Rect.fromCenter(center: Offset(c.dx, my + r * .2), width: r * .24, height: r * .13), Paint()..color = const Color(0xFFFF8FA3));
      case Mood.sad:
        canvas.drawPath(Path()..moveTo(c.dx - r * .18, my + r * .14)..quadraticBezierTo(c.dx, my - r * .08, c.dx + r * .18, my + r * .14), mouth);
        canvas.drawOval(Rect.fromCenter(center: Offset(c.dx + r * .5, eyeY + r * .32 + (t * r * .2)), width: r * .1, height: r * .16), Paint()..color = const Color(0xFF7CC4FF));
      case Mood.think:
        canvas.drawLine(Offset(c.dx - r * .12, my + r * .06), Offset(c.dx + r * .16, my), mouth);
    }

    // نقطة مضيئة تدور (رمز نُقطة)
    final ang = t * 2 * math.pi;
    final orb = Offset(c.dx + math.cos(ang) * r * 1.2, c.dy - r * .9 + math.sin(ang) * r * .25);
    canvas.drawCircle(orb, s * .035, Paint()..color = GC.gold..maskFilter = MaskFilter.blur(BlurStyle.normal, s * .012));
    canvas.drawCircle(orb, s * .02, Paint()..color = Colors.white);

    _drawHat(canvas, size, c, r, eyeY);
  }

  void _drawHat(Canvas canvas, Size size, Offset c, double r, double eyeY) {
    final s = size.width;
    final top = c.dy - r;
    switch (hat) {
      case 1: // قبعة حفلة
        final p = Path()..moveTo(c.dx - r * .42, top + r * .12)..lineTo(c.dx + r * .05, top - r * .75)..lineTo(c.dx + r * .45, top + r * .1)..close();
        canvas.drawPath(p, Paint()..shader = const LinearGradient(colors: [Color(0xFFFF6B9D), Color(0xFFFFC53D)]).createShader(Rect.fromLTWH(c.dx - r * .5, top - r * .8, r, r * .9)));
        canvas.drawCircle(Offset(c.dx + r * .05, top - r * .77), r * .1, Paint()..color = Colors.white);
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(Offset(c.dx - r * .18 + i * r * .2, top - r * .12 - i * r * .08), r * .05, Paint()..color = Colors.white.withValues(alpha: .9));
        }
      case 2: // تاج
        final p = Path()
          ..moveTo(c.dx - r * .5, top + r * .08)
          ..lineTo(c.dx - r * .5, top - r * .5)
          ..lineTo(c.dx - r * .25, top - r * .22)
          ..lineTo(c.dx, top - r * .62)
          ..lineTo(c.dx + r * .25, top - r * .22)
          ..lineTo(c.dx + r * .5, top - r * .5)
          ..lineTo(c.dx + r * .5, top + r * .08)
          ..close();
        canvas.drawPath(p, Paint()..color = GC.gold);
        canvas.drawPath(p, Paint()..color = const Color(0xFFC98F00)..style = PaintingStyle.stroke..strokeWidth = s * .014);
        canvas.drawCircle(Offset(c.dx, top - r * .1), r * .07, Paint()..color = GC.red);
      case 3: // نظارة
        final p = Paint()..color = GC.petrol..style = PaintingStyle.stroke..strokeWidth = s * .025;
        canvas.drawCircle(Offset(c.dx - r * .36, eyeY), r * .24, p);
        canvas.drawCircle(Offset(c.dx + r * .36, eyeY), r * .24, p);
        canvas.drawLine(Offset(c.dx - r * .12, eyeY), Offset(c.dx + r * .12, eyeY), p);
      case 4: // سماعات
        final p = Paint()..color = GC.petrol..style = PaintingStyle.stroke..strokeWidth = s * .035..strokeCap = StrokeCap.round;
        canvas.drawArc(Rect.fromCircle(center: c, radius: r * 1.02), math.pi, math.pi, false, p);
        final cup = Paint()..color = GC.orange;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx - r * 1.02, c.dy), width: r * .22, height: r * .5), Radius.circular(r * .08)), cup);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx + r * 1.02, c.dy), width: r * .22, height: r * .5), Radius.circular(r * .08)), cup);
      case 5: // قبعة ساحر
        final brim = Rect.fromCenter(center: Offset(c.dx, top + r * .1), width: r * 1.5, height: r * .26);
        final cone = Path()..moveTo(c.dx - r * .5, top + r * .08)..quadraticBezierTo(c.dx - r * .1, top - r * .5, c.dx + r * .2, top - r * .95)..quadraticBezierTo(c.dx + r * .3, top - r * .4, c.dx + r * .5, top + r * .08)..close();
        canvas.drawPath(cone, Paint()..color = const Color(0xFF5B3FA0));
        canvas.drawOval(brim, Paint()..color = const Color(0xFF47307F));
        canvas.drawCircle(Offset(c.dx + r * .02, top - r * .3), r * .07, Paint()..color = GC.gold);
        canvas.drawCircle(Offset(c.dx - r * .12, top - r * .05), r * .045, Paint()..color = GC.gold);
      case 6: // شريط رأس
        final band = Path()..moveTo(c.dx - r * .86, c.dy - r * .45)..quadraticBezierTo(c.dx, c.dy - r * 1.02, c.dx + r * .86, c.dy - r * .45);
        canvas.drawPath(band, Paint()..color = GC.red..style = PaintingStyle.stroke..strokeWidth = s * .05..strokeCap = StrokeCap.round);
        canvas.drawCircle(Offset(c.dx + r * .62, c.dy - r * .62), r * .12, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter old) => old.t != t || old.mood != mood || old.color != color || old.hat != hat;
}

// ───────────────────────── كونفيتي ─────────────────────────

class Confetti extends StatefulWidget {
  /// غيّر هذا الرقم لإطلاق انفجار جديد.
  final int trigger;
  final int count;
  const Confetti({super.key, required this.trigger, this.count = 70});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _Piece {
  final double x, vx, vy, size, spin, phase;
  final Color color;
  final int shape;
  const _Piece(this.x, this.vx, this.vy, this.size, this.spin, this.phase, this.color, this.shape);
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  List<_Piece> pieces = [];

  static const _colors = [GC.orange, GC.gold, GC.teal, Color(0xFFE86A9A), GC.blue, GC.green, Colors.white];

  void _burst() {
    final r = math.Random();
    pieces = List.generate(
      widget.count,
      (_) => _Piece(.2 + r.nextDouble() * .6, (r.nextDouble() - .5) * 1.1, -(0.6 + r.nextDouble() * 1.1), 5 + r.nextDouble() * 7, (r.nextDouble() - .5) * 14, r.nextDouble() * 6, _colors[r.nextInt(_colors.length)], r.nextInt(3)),
    );
    c.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    if (widget.trigger > 0) WidgetsBinding.instance.addPostFrameCallback((_) => _burst());
  }

  @override
  void didUpdateWidget(covariant Confetti old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && widget.trigger > 0) _burst();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: c,
          builder: (context, _) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(pieces, c.value)),
        ),
      );
}

class _ConfettiPainter extends CustomPainter {
  final List<_Piece> pieces;
  final double t;
  _ConfettiPainter(this.pieces, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    for (final p in pieces) {
      final time = t * 1.9;
      final x = p.x * size.width + p.vx * size.width * time * .5;
      final y = size.height * .45 + p.vy * size.height * time * .55 + .5 * size.height * 1.5 * time * time * .5;
      final alpha = t > .75 ? (1 - t) / .25 : 1.0;
      final paint = Paint()..color = p.color.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble());
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.phase + t * p.spin);
      switch (p.shape) {
        case 0:
          canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * .55), paint);
        case 1:
          canvas.drawCircle(Offset.zero, p.size * .45, paint);
        default:
          final path = Path()..moveTo(0, -p.size * .6)..lineTo(p.size * .5, p.size * .5)..lineTo(-p.size * .5, p.size * .5)..close();
          canvas.drawPath(path, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

// ───────────────────────── زعيم الوحدة ─────────────────────────

class BossMonster extends StatefulWidget {
  final int world;
  final double size;
  final bool hit;
  final bool defeated;
  const BossMonster({super.key, required this.world, this.size = 110, this.hit = false, this.defeated = false});

  @override
  State<BossMonster> createState() => _BossMonsterState();
}

class _BossMonsterState extends State<BossMonster> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (context, _) {
          final bob = math.sin(c.value * 2 * math.pi) * widget.size * .04;
          final shake = widget.hit ? math.sin(c.value * 40 * math.pi) * widget.size * .04 : 0.0;
          return Opacity(
            opacity: widget.defeated ? .35 : 1,
            child: Transform.translate(
              offset: Offset(shake, bob),
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(painter: _BossPainter(widget.world, widget.hit, widget.defeated, c.value)),
              ),
            ),
          );
        },
      );
}

class _BossPainter extends CustomPainter {
  final int world;
  final bool hit;
  final bool defeated;
  final double t;
  _BossPainter(this.world, this.hit, this.defeated, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final base = hit ? GC.red : GC.world(world);
    final c = Offset(s * .5, s * .55);
    final r = s * .36;
    // قرون / أذرع حسب العالم
    final horn = Paint()..color = GC.shade(base, .12);
    switch (world % 4) {
      case 0:
        for (final d in [-1.0, 1.0]) {
          canvas.drawPath(Path()..moveTo(c.dx + d * r * .5, c.dy - r * .8)..lineTo(c.dx + d * r * .9, c.dy - r * 1.35)..lineTo(c.dx + d * r * .15, c.dy - r * .95)..close(), horn);
        }
      case 1:
        for (var i = -1; i <= 1; i++) {
          canvas.drawCircle(Offset(c.dx + i * r * .55, c.dy - r * 1.0), r * .16, horn);
        }
      case 2:
        canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy - r * 1.4), Paint()..color = GC.shade(base, .2)..strokeWidth = s * .03);
        canvas.drawCircle(Offset(c.dx, c.dy - r * 1.45), r * .13, Paint()..color = GC.gold);
      default:
        for (final d in [-1.0, 1.0]) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(c.dx + d * r * 1.05, c.dy), width: r * .3, height: r * .6), Radius.circular(r * .1)), horn);
        }
    }
    canvas.drawOval(Rect.fromCenter(center: Offset(s * .5, s * .95), width: r * 1.6, height: s * .07), Paint()..color = Colors.black.withValues(alpha: .1));
    final body = Paint()..shader = RadialGradient(center: const Alignment(-.4, -.5), colors: [GC.tint(base, .2), base, GC.shade(base, .12)]).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, body);
    // عيون شريرة
    for (final d in [-1.0, 1.0]) {
      final e = Offset(c.dx + d * r * .36, c.dy - r * .1);
      if (defeated) {
        final x = Paint()..color = Colors.white..strokeWidth = s * .03..strokeCap = StrokeCap.round;
        canvas.drawLine(e.translate(-r * .1, -r * .1), e.translate(r * .1, r * .1), x);
        canvas.drawLine(e.translate(r * .1, -r * .1), e.translate(-r * .1, r * .1), x);
      } else {
        canvas.drawOval(Rect.fromCenter(center: e, width: r * .34, height: r * .3), Paint()..color = Colors.white);
        canvas.drawCircle(e.translate(0, r * .02), r * .09, Paint()..color = GC.petrol);
        canvas.drawLine(e.translate(-d * r * .22, -r * .26), e.translate(d * r * .14, -r * .14), Paint()..color = GC.petrol..strokeWidth = s * .03..strokeCap = StrokeCap.round);
      }
    }
    // فم بأسنان
    final my = c.dy + r * .35;
    final mouth = Path()..moveTo(c.dx - r * .4, my)..quadraticBezierTo(c.dx, my + (hit ? r * .1 : r * .35), c.dx + r * .4, my)..close();
    canvas.drawPath(mouth, Paint()..color = GC.petrol);
    for (var i = 0; i < 3; i++) {
      final x = c.dx - r * .25 + i * r * .25;
      canvas.drawPath(Path()..moveTo(x - r * .06, my)..lineTo(x, my + r * .13)..lineTo(x + r * .06, my)..close(), Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _BossPainter old) => true;
}
