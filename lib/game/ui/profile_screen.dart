import 'package:flutter/material.dart';

import '../core/game_store.dart';
import '../core/shop.dart';
import 'fx.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _rename(BuildContext context, GameStore store) async {
    final c = TextEditingController(text: store.name);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('اسمك في اللعبة', style: TextStyle(fontWeight: FontWeight.w900)),
        content: TextField(controller: c, maxLength: 16, autofocus: true, decoration: const InputDecoration(hintText: 'اكتب اسمك')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(c.text), child: const Text('حفظ', style: TextStyle(fontWeight: FontWeight.w900))),
        ],
      ),
    );
    c.dispose();
    if (res != null && res.trim().isNotEmpty) await store.rename(res);
  }

  Future<void> _buy(BuildContext context, GameStore store, ShopItem item, bool isColor) async {
    final ok = await store.buyOrEquip(item, isColor: isColor);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('محتاج ${item.price} جوهرة. عندك ${store.gems} فقط، كمّل الدروس لتجمع المزيد!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = GameStore.instance;
    return AnimatedBuilder(
      animation: Listenable.merge([store, store.progress]),
      builder: (context, _) => Scaffold(
        backgroundColor: GC.bg,
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 30), children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [GC.petrol, Color(0xFF0B5B5B)]), borderRadius: BorderRadius.circular(28)),
              child: Column(children: [
                Mascot(size: 150, mood: Mood.cheer, colorIndex: store.colorIndex, hatIndex: store.hatIndex),
                GestureDetector(
                  onTap: () => _rename(context, store),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(store.name.isEmpty ? 'بطل نُقطة' : store.name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 6),
                    const Icon(Icons.edit_rounded, color: Colors.white70, size: 18),
                  ]),
                ),
                Text('المستوى ${store.level} • ${store.title}', style: const TextStyle(color: Color(0xFFBFE3DE), fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  StatPill(icon: Icons.diamond_rounded, text: '${store.gems}', color: GC.blue),
                  const SizedBox(width: 8),
                  StatPill(icon: Icons.local_fire_department_rounded, text: '${store.streak}', color: GC.orange),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            const Text('متجر نُقطة 🛍️', style: TextStyle(color: GC.petrol, fontSize: 20, fontWeight: FontWeight.w900)),
            const Text('اشتر ألوانًا وإكسسوارات بالجواهر اللي بتكسبها', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const Text('لون نُقطة', style: TextStyle(color: GC.ink, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: colorItems.map((it) {
                final owned = store.owned.contains(it.id);
                final sel = store.colorIndex == it.index;
                return GestureDetector(
                  onTap: () => _buy(context, store, it, true),
                  child: Container(
                    width: 92,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: sel ? GC.orange : GC.line, width: 2.5)),
                    child: Column(children: [
                      Container(width: 38, height: 38, decoration: BoxDecoration(color: Color(mascotColors[it.index]), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), boxShadow: const [BoxShadow(color: GC.line, blurRadius: 4)])),
                      const SizedBox(height: 5),
                      Text(it.name, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w800, fontSize: 12.5)),
                      Text(sel ? 'مُستخدم' : (owned ? 'مملوك' : '${it.price} 💎'), style: TextStyle(color: sel ? GC.orange : GC.muted, fontWeight: FontWeight.w900, fontSize: 12)),
                    ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('إكسسوارات', style: TextStyle(color: GC.ink, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: hatItems.map((it) {
                final owned = store.owned.contains(it.id);
                final sel = store.hatIndex == it.index;
                return GestureDetector(
                  onTap: () => _buy(context, store, it, false),
                  child: Container(
                    width: 104,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: sel ? GC.orange : GC.line, width: 2.5)),
                    child: Column(children: [
                      Mascot(size: 66, mood: Mood.happy, colorIndex: store.colorIndex, hatIndex: it.index),
                      Text(it.name, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w800, fontSize: 12.5)),
                      Text(sel ? 'مُستخدم' : (owned ? 'مملوك' : '${it.price} 💎'), style: TextStyle(color: sel ? GC.orange : GC.muted, fontWeight: FontWeight.w900, fontSize: 12)),
                    ]),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(20), border: Border.all(color: GC.line)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('عن نُقطة', style: TextStyle(color: GC.petrol, fontWeight: FontWeight.w900, fontSize: 17)),
                SizedBox(height: 6),
                Text('لعبة تعليمية تفاعلية لمقرر الرياضيات للصف الأول الإعدادي – الفصل الدراسي الأول. تعمل دون إنترنت وتحفظ تقدمك على جهازك.', style: TextStyle(color: GC.ink, height: 1.7)),
                SizedBox(height: 10),
                Text('صاحب الفكرة والتطوير: فارس منجي', style: TextStyle(color: GC.teal, fontWeight: FontWeight.w900)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
