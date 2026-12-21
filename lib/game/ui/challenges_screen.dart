import 'package:flutter/material.dart';

import '../../data/curriculum.dart';
import '../core/game_store.dart';
import 'arcade_screen.dart';
import 'fx.dart';
import 'launchers.dart';
import 'map_screen.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = GameStore.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([store, store.progress]),
      builder: (context, _) {
        final mistakes = store.mistakes.length;
        final weak = store.weakestLessons;
        return Scaffold(
          backgroundColor: GC.bg,
          body: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 30), children: [
              const Text('التحديات', style: TextStyle(color: GC.petrol, fontSize: 28, fontWeight: FontWeight.w900)),
              const Text('ألعاب سريعة تقوّي مهاراتك وتكسّبك جواهر', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _Card(
                emoji: '📅',
                title: 'تحدّي اليوم',
                subtitle: store.dailyDoneToday ? 'أنجزته اليوم ✅ — ارجع بكرة لتحدٍّ جديد' : '5 أسئلة جديدة كل يوم + مكافأة جواهر',
                color: GC.orange,
                tag: store.dailyDoneToday ? 'تم' : 'جديد',
                onTap: () => openPractice(context, dailyConfig()),
              ),
              _Card(
                emoji: '⏱️',
                title: 'سباق الدقيقة',
                subtitle: 'أفضل رقم لك: ${store.arcadeBest} نقطة',
                color: GC.blue,
                tag: 'سريع',
                onTap: () => Navigator.of(context).push(gameRoute(const ArcadeScreen())),
              ),
              _Card(
                emoji: '🔧',
                title: 'معمل الأخطاء',
                subtitle: mistakes == 0 ? 'ما عندكش أخطاء محفوظة، برافو!' : '$mistakes سؤال أخطأت فيه — صحّحهم وخد خبرة',
                color: GC.red,
                tag: mistakes == 0 ? null : '$mistakes',
                onTap: mistakes == 0 ? null : () => openPractice(context, reviewConfig()),
              ),
              _Card(
                emoji: '💪',
                title: 'تقوية نقاط الضعف',
                subtitle: weak.isEmpty ? 'العب درسًا أولًا ليحدد التطبيق نقاط ضعفك' : 'يركّز على: ${weak.map((i) => allLessons[i].title).join('، ')}',
                color: GC.teal,
                tag: null,
                onTap: weak.isEmpty ? null : () => openPractice(context, weakConfig()),
              ),
              const SizedBox(height: 10),
              const Text('معارك الزعماء', style: TextStyle(color: GC.petrol, fontSize: 19, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Row(
                children: List.generate(curriculum.length, (u) {
                  final open = store.isBossUnlocked(u);
                  final done = store.bossesDefeated.contains(u);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => showBossSheet(context, u),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: done ? GC.green : GC.line, width: 2)),
                        child: Column(children: [
                          Opacity(opacity: open ? 1 : .4, child: BossMonster(world: u, size: 58, defeated: done)),
                          Text(done ? '✅' : (open ? 'جاهز' : '🔒'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: GC.muted)),
                        ]),
                      ),
                    ),
                  );
                }),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final String? tag;
  final VoidCallback? onTap;
  const _Card({required this.emoji, required this.title, required this.subtitle, required this.color, required this.tag, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    final c = on ? color : const Color(0xFFB4C0BD);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(22), border: Border.all(color: c.withValues(alpha: .6), width: 2), boxShadow: [BoxShadow(color: c.withValues(alpha: .35), offset: const Offset(0, 4))]),
        child: Row(children: [
          Container(width: 58, height: 58, alignment: Alignment.center, decoration: BoxDecoration(color: c.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)), child: Text(emoji, style: const TextStyle(fontSize: 30))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: GC.ink, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w700, fontSize: 13, height: 1.45)),
            ]),
          ),
          if (tag != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(14)),
              child: Text(tag!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
            ),
        ]),
      ),
    );
  }
}
