import 'package:flutter/material.dart';

import 'challenges_screen.dart';
import 'fx.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';

class GameShell extends StatefulWidget {
  const GameShell({super.key});

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  int tab = 0;

  static const _pages = <Widget>[AdventureScreen(), ChallengesScreen(), RewardsScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: GC.bg,
        body: IndexedStack(index: tab, children: _pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(color: GC.paper, border: Border(top: BorderSide(color: GC.line, width: 2))),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Row(children: [
                _item(0, Icons.map_rounded, 'الرحلة'),
                _item(1, Icons.sports_esports_rounded, 'التحديات'),
                _item(2, Icons.emoji_events_rounded, 'جوائزي'),
                _item(3, Icons.face_rounded, 'أنا'),
              ]),
            ),
          ),
        ),
      );

  Widget _item(int i, IconData icon, String label) {
    final sel = tab == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Sfx.tap();
          setState(() => tab = i);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(color: sel ? GC.paleOrange : Colors.transparent, borderRadius: BorderRadius.circular(16), border: Border.all(color: sel ? GC.orange.withValues(alpha: .5) : Colors.transparent, width: 2)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedScale(duration: const Duration(milliseconds: 180), scale: sel ? 1.15 : 1, child: Icon(icon, size: 27, color: sel ? GC.orange : GC.muted)),
            Text(label, style: TextStyle(color: sel ? GC.orange : GC.muted, fontWeight: FontWeight.w900, fontSize: 11.5)),
          ]),
        ),
      ),
    );
  }
}
