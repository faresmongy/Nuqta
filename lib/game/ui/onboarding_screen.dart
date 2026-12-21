import 'package:flutter/material.dart';

import '../core/game_store.dart';
import '../core/shop.dart';
import 'fx.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController name = TextEditingController();
  int color = 0;
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (saving) return;
    setState(() => saving = true);
    await GameStore.instance.completeOnboarding(name.text.trim().isEmpty ? 'بطل' : name.text, color);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GC.bg,
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 10),
            Center(child: Mascot(size: 170, mood: Mood.cheer, colorIndex: color)),
            const SizedBox(height: 6),
            const Text('أنا نُقطة! 👋', textAlign: TextAlign.center, style: TextStyle(color: GC.petrol, fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('هنسافر سوا عبر 4 عوالم رياضيات، نهزم الزعماء ونجمع النجوم والجواهر. تحب أنادي عليك إزاي؟', textAlign: TextAlign.center, style: TextStyle(color: GC.muted, fontWeight: FontWeight.w700, height: 1.7, fontSize: 15.5)),
            const SizedBox(height: 22),
            TextField(
              controller: name,
              maxLength: 16,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              decoration: InputDecoration(
                hintText: 'اكتب اسمك',
                filled: true,
                fillColor: GC.paper,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: GC.line, width: 2)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: GC.line, width: 2)),
              ),
            ),
            const SizedBox(height: 10),
            const Text('اختر لوني المفضل', textAlign: TextAlign.center, style: TextStyle(color: GC.ink, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(mascotColors.length, (i) {
                return GestureDetector(
                  onTap: () => setState(() => color = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: i == color ? 46 : 38,
                    height: i == color ? 46 : 38,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(color: Color(mascotColors[i]), shape: BoxShape.circle, border: Border.all(color: i == color ? GC.petrol : Colors.white, width: 3), boxShadow: const [BoxShadow(color: GC.line, blurRadius: 5)]),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            ChunkyButton(label: 'يلا نبدأ المغامرة!', icon: Icons.rocket_launch_rounded, onTap: _go),
          ]),
        ),
      );
}
