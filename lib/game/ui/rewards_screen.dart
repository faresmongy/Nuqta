import 'package:flutter/material.dart';

import '../../data/curriculum.dart';
import '../core/badges.dart';
import '../core/game_store.dart';
import 'fx.dart';
import 'launchers.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = GameStore.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([store, store.progress]),
      builder: (context, _) {
        final acc = store.totalAnswered == 0 ? 0 : (store.totalCorrect * 100 / store.totalAnswered).round();
        return Scaffold(
          backgroundColor: GC.bg,
          body: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 30), children: [
              const Text('جوائزي', style: TextStyle(color: GC.petrol, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.0,
                children: [
                  _Stat(Icons.bolt_rounded, GC.orange, '${store.xp}', 'نقاط الخبرة'),
                  _Stat(Icons.check_circle_rounded, GC.green, '$acc%', 'دقة الإجابات'),
                  _Stat(Icons.local_fire_department_rounded, GC.red, '${store.bestStreak}', 'أطول سلسلة أيام'),
                  _Stat(Icons.star_rounded, GC.gold, '${store.progress.totalStars}/${totalLessons * 3}', 'النجوم'),
                ],
              ),
              const SizedBox(height: 20),
              Row(children: [
                const Text('إتقان الدروس', style: TextStyle(color: GC.petrol, fontSize: 19, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text('${store.badges.length}/${allBadges.length} شارة', style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 8),
              ...List.generate(totalLessons, (i) {
                final tried = store.attempts[i] > 0;
                return Container(
                  margin: const EdgeInsets.only(bottom: 7),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(14), border: Border.all(color: GC.line)),
                  child: Row(children: [
                    Text(allLessons[i].icon, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Expanded(flex: 3, child: Text(allLessons[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w800, fontSize: 13.5))),
                    Expanded(flex: 3, child: GameProgressBar(value: tried ? store.mastery[i] : 0, color: GC.world(unitOfLesson(i)), height: 10)),
                    const SizedBox(width: 8),
                    SizedBox(width: 38, child: Text(tried ? '${(store.mastery[i] * 100).round()}%' : '—', textAlign: TextAlign.end, style: const TextStyle(color: GC.muted, fontWeight: FontWeight.w900, fontSize: 12))),
                  ]),
                );
              }),
              const SizedBox(height: 18),
              const Text('الشارات', style: TextStyle(color: GC.petrol, fontSize: 19, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: .86,
                children: allBadges.map((b) {
                  final got = store.badges.contains(b.id);
                  return GestureDetector(
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        title: Text('${b.emoji} ${b.title}', style: const TextStyle(fontWeight: FontWeight.w900)),
                        content: Text(got ? 'حصلت عليها! ${b.description}' : 'كيف تحصل عليها: ${b.description}'),
                        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('حسنًا'))],
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: got ? GC.paper : const Color(0xFFEEF2F1), borderRadius: BorderRadius.circular(18), border: Border.all(color: got ? GC.gold : GC.line, width: 2)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Opacity(opacity: got ? 1 : .25, child: Text(b.emoji, style: const TextStyle(fontSize: 34))),
                        const SizedBox(height: 4),
                        Text(b.title, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: got ? GC.ink : GC.muted, fontWeight: FontWeight.w900, fontSize: 12)),
                      ]),
                    ),
                  );
                }).toList(),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  const _Stat(this.icon, this.color, this.value, this.label);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: GC.line), boxShadow: const [BoxShadow(color: GC.line, offset: Offset(0, 3))]),
        child: Row(children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 8),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: const TextStyle(color: GC.ink, fontSize: 21, fontWeight: FontWeight.w900)),
              Text(label, style: const TextStyle(color: GC.muted, fontSize: 12, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      );
}
