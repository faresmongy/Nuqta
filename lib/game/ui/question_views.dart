import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/bidi.dart';
import '../core/model.dart';
import 'fx.dart';

enum Verdict { correct, wrong, notSimplified }

/// وسيط بين الشاشة الأم وواجهة السؤال: يخبرها هل الإجابة جاهزة، ويفحصها عند الطلب.
class QController extends ChangeNotifier {
  bool ready = false;
  Verdict Function()? _check;

  void update({required bool ready, Verdict Function()? check}) {
    this.ready = ready;
    _check = check;
    notifyListeners();
  }

  Verdict? check() => _check?.call();
}

class QuestionView extends StatefulWidget {
  final GameQuestion q;
  final QController ctrl;
  final bool locked;
  final bool hintUsed;
  final bool instant;
  final void Function(Verdict v)? onInstant;
  final Color accent;

  const QuestionView({
    super.key,
    required this.q,
    required this.ctrl,
    required this.locked,
    required this.hintUsed,
    this.instant = false,
    this.onInstant,
    this.accent = GC.teal,
  });

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  String get _typeLabel => switch (widget.q.type) {
        QType.choice => 'اختر الإجابة الصحيحة',
        QType.trueFalse => 'صح أم خطأ؟',
        QType.input => 'اكتب الإجابة',
        QType.order => 'رتّب الخطوات: المس الخطوة لتضعها في مكانها',
        QType.match => 'وصّل كل عنصر بما يناسبه',
      };

  @override
  Widget build(BuildContext context) {
    final q = widget.q;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: widget.accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
          child: Text(_typeLabel, style: TextStyle(color: widget.accent, fontWeight: FontWeight.w900, fontSize: 12)),
        ),
        const SizedBox(height: 12),
        Text(bidiMath(q.prompt), style: const TextStyle(color: GC.ink, fontSize: 21, fontWeight: FontWeight.w800, height: 1.55)),
        const SizedBox(height: 18),
        switch (q.type) {
          QType.choice => _ChoiceView(q: q, ctrl: widget.ctrl, locked: widget.locked, hintUsed: widget.hintUsed, instant: widget.instant, onInstant: widget.onInstant, accent: widget.accent),
          QType.trueFalse => _TrueFalseView(q: q, ctrl: widget.ctrl, locked: widget.locked, instant: widget.instant, onInstant: widget.onInstant),
          QType.input => _InputView(q: q, ctrl: widget.ctrl, locked: widget.locked),
          QType.order => _OrderView(q: q, ctrl: widget.ctrl, locked: widget.locked),
          QType.match => _MatchView(q: q, ctrl: widget.ctrl, locked: widget.locked),
        },
      ],
    );
  }
}

// ───────────────────────── اختيار من متعدد ─────────────────────────

enum _TileState { idle, selected, correct, wrong, faded }

class _OptionTile extends StatelessWidget {
  final String text;
  final _TileState state;
  final VoidCallback? onTap;
  final Color accent;
  final String? badge;
  const _OptionTile({required this.text, required this.state, required this.onTap, required this.accent, this.badge});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color fg) = switch (state) {
      _TileState.idle => (GC.paper, GC.line, GC.ink),
      _TileState.selected => (accent.withValues(alpha: .1), accent, GC.ink),
      _TileState.correct => (GC.paleGreen, GC.green, GC.ink),
      _TileState.wrong => (GC.paleRed, GC.red, GC.ink),
      _TileState.faded => (const Color(0xFFF1F4F3), GC.line, const Color(0xFFB4C0BD)),
    };
    return GestureDetector(
      onTap: state == _TileState.faded ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 2),
          boxShadow: [BoxShadow(color: border.withValues(alpha: .7), offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          if (badge != null)
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: border.withValues(alpha: .18), shape: BoxShape.circle),
              child: Text(badge!, style: TextStyle(color: fg, fontWeight: FontWeight.w900, fontSize: 13)),
            ),
          if (badge != null) const SizedBox(width: 12),
          Expanded(child: Text(bidiMath(text), style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800, height: 1.4))),
          if (state == _TileState.correct) const Icon(Icons.check_circle_rounded, color: GC.green),
          if (state == _TileState.wrong) const Icon(Icons.cancel_rounded, color: GC.red),
        ]),
      ),
    );
  }
}

class _ChoiceView extends StatefulWidget {
  final GameQuestion q;
  final QController ctrl;
  final bool locked;
  final bool hintUsed;
  final bool instant;
  final void Function(Verdict v)? onInstant;
  final Color accent;
  const _ChoiceView({required this.q, required this.ctrl, required this.locked, required this.hintUsed, required this.instant, required this.onInstant, required this.accent});

  @override
  State<_ChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends State<_ChoiceView> {
  int? selected;

  Set<int> get eliminated {
    if (!widget.hintUsed) return {};
    final wrong = [for (var i = 0; i < widget.q.options.length; i++) if (i != widget.q.answerIndex) i];
    return wrong.take(2).toSet();
  }

  Verdict _verdict() => selected == widget.q.answerIndex ? Verdict.correct : Verdict.wrong;

  void _tap(int i) {
    if (widget.locked) return;
    setState(() => selected = i);
    if (widget.instant) {
      widget.onInstant?.call(_verdict());
    } else {
      widget.ctrl.update(ready: true, check: _verdict);
    }
  }

  @override
  Widget build(BuildContext context) {
    final el = eliminated;
    const letters = ['أ', 'ب', 'ج', 'د'];
    return Column(
      children: List.generate(widget.q.options.length, (i) {
        var st = _TileState.idle;
        if (el.contains(i) && selected != i) st = _TileState.faded;
        if (selected == i) st = _TileState.selected;
        if (widget.locked) {
          if (i == widget.q.answerIndex) {
            st = _TileState.correct;
          } else if (selected == i) {
            st = _TileState.wrong;
          } else if (st == _TileState.selected) {
            st = _TileState.idle;
          }
        }
        return _OptionTile(text: widget.q.options[i], state: st, onTap: () => _tap(i), accent: widget.accent, badge: i < letters.length ? letters[i] : null);
      }),
    );
  }
}

class _TrueFalseView extends StatefulWidget {
  final GameQuestion q;
  final QController ctrl;
  final bool locked;
  final bool instant;
  final void Function(Verdict v)? onInstant;
  const _TrueFalseView({required this.q, required this.ctrl, required this.locked, required this.instant, required this.onInstant});

  @override
  State<_TrueFalseView> createState() => _TrueFalseViewState();
}

class _TrueFalseViewState extends State<_TrueFalseView> {
  int? selected;

  Verdict _verdict() => selected == widget.q.answerIndex ? Verdict.correct : Verdict.wrong;

  void _tap(int i) {
    if (widget.locked) return;
    setState(() => selected = i);
    if (widget.instant) {
      widget.onInstant?.call(_verdict());
    } else {
      widget.ctrl.update(ready: true, check: _verdict);
    }
  }

  Widget _tile(int i, String label, IconData icon, Color color) {
    var bg = GC.paper;
    var border = GC.line;
    if (selected == i) {
      bg = color.withValues(alpha: .12);
      border = color;
    }
    if (widget.locked) {
      if (i == widget.q.answerIndex) {
        bg = GC.paleGreen;
        border = GC.green;
      } else if (selected == i) {
        bg = GC.paleRed;
        border = GC.red;
      } else {
        bg = GC.paper;
        border = GC.line;
      }
    }
    return Expanded(
      child: GestureDetector(
        onTap: () => _tap(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 128,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22), border: Border.all(color: border, width: 2.5), boxShadow: [BoxShadow(color: border.withValues(alpha: .7), offset: const Offset(0, 4))]),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 44, color: color),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: GC.ink, fontSize: 21, fontWeight: FontWeight.w900)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Row(children: [
        _tile(0, 'صح', Icons.check_circle_rounded, GC.green),
        const SizedBox(width: 14),
        _tile(1, 'خطأ', Icons.cancel_rounded, GC.red),
      ]);
}

// ───────────────────────── إجابة مكتوبة ─────────────────────────

class _InputView extends StatefulWidget {
  final GameQuestion q;
  final QController ctrl;
  final bool locked;
  const _InputView({required this.q, required this.ctrl, required this.locked});

  @override
  State<_InputView> createState() => _InputViewState();
}

class _InputViewState extends State<_InputView> {
  String text = '';
  Verdict? shown;

  Verdict _verdict() {
    final r = checkInput(widget.q, text);
    final v = switch (r) {
      CheckResult.correct => Verdict.correct,
      CheckResult.wrong => Verdict.wrong,
      CheckResult.notSimplified => Verdict.notSimplified,
    };
    setState(() => shown = v);
    return v;
  }

  void _press(String k) {
    if (widget.locked) return;
    Sfx.tap();
    setState(() {
      shown = null;
      if (k == '⌫') {
        if (text.isNotEmpty) text = text.substring(0, text.length - 1);
      } else if (k == 'مسح') {
        text = '';
      } else if (text.length < 9) {
        if (k == '-' && text.isNotEmpty) return;
        if (k == '.' && (text.contains('.') || text.contains('/') || text.isEmpty || text == '-')) return;
        if (k == '/' && (text.contains('/') || text.contains('.') || text.isEmpty || text == '-')) return;
        text += k;
      }
    });
    widget.ctrl.update(ready: text.isNotEmpty && text != '-', check: _verdict);
  }

  Widget _key(String label, {int flex = 1, IconData? icon, Color? color}) => Expanded(
        flex: flex,
        child: GestureDetector(
          onTap: () => _press(label),
          child: Container(
            height: 52,
            margin: const EdgeInsets.all(4),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color ?? GC.paper, borderRadius: BorderRadius.circular(14), border: Border.all(color: GC.line, width: 1.5), boxShadow: const [BoxShadow(color: GC.line, offset: Offset(0, 3))]),
            child: icon != null ? Icon(icon, color: GC.ink) : Text(label, style: const TextStyle(color: GC.ink, fontSize: 21, fontWeight: FontWeight.w900)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    var border = GC.line;
    var bg = GC.paper;
    if (shown == Verdict.correct) {
      border = GC.green;
      bg = GC.paleGreen;
    } else if (shown == Verdict.wrong) {
      border = GC.red;
      bg = GC.paleRed;
    } else if (shown == Verdict.notSimplified) {
      border = GC.orange;
      bg = GC.paleOrange;
    } else if (text.isNotEmpty) {
      border = GC.teal;
    }
    return Column(children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        height: 70,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: border, width: 2.5)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(text.isEmpty ? '؟' : text, style: TextStyle(color: text.isEmpty ? GC.muted : GC.ink, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1)),
            if (widget.q.unit.isNotEmpty) ...[
              const SizedBox(width: 10),
              Directionality(textDirection: TextDirection.rtl, child: Text(widget.q.unit, style: const TextStyle(color: GC.muted, fontSize: 18, fontWeight: FontWeight.w800))),
            ],
          ]),
        ),
      ),
      if (shown == Verdict.notSimplified)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('إجابتك صحيحة لكن بسّط الكسر أولًا ✨', style: TextStyle(color: GC.orange, fontWeight: FontWeight.w900)),
        ),
      const SizedBox(height: 14),
      if (!widget.locked)
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(children: [
            Row(children: [_key('7'), _key('8'), _key('9'), _key('⌫', icon: Icons.backspace_outlined, color: GC.mint)]),
            Row(children: [_key('4'), _key('5'), _key('6'), _key('-', color: GC.mint)]),
            Row(children: [_key('1'), _key('2'), _key('3'), _key('/', color: GC.mint)]),
            Row(children: [_key('0'), _key('.', color: GC.mint), _key('مسح', flex: 2, color: GC.mint)]),
          ]),
        ),
    ]);
  }
}

// ───────────────────────── ترتيب ─────────────────────────

class _OrderView extends StatefulWidget {
  final GameQuestion q;
  final QController ctrl;
  final bool locked;
  const _OrderView({required this.q, required this.ctrl, required this.locked});

  @override
  State<_OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<_OrderView> {
  late final List<int> shuffled;
  final List<int> placed = []; // مواضع داخل shuffled
  
  @override
  void initState() {
    super.initState();
    final r = math.Random(widget.q.prompt.hashCode ^ widget.q.items.length);
    shuffled = List.generate(widget.q.items.length, (i) => i)..shuffle(r);
    if (shuffled.length > 1) {
      var guard = 0;
      while (_inOrder(shuffled) && guard < 10) {
        shuffled.shuffle(r);
        guard++;
      }
    }
  }

  bool _inOrder(List<int> l) {
    for (var i = 0; i < l.length; i++) {
      if (l[i] != i) return false;
    }
    return true;
  }

  Verdict _verdict() {
    for (var i = 0; i < placed.length; i++) {
      if (shuffled[placed[i]] != i) return Verdict.wrong;
    }
    return Verdict.correct;
  }

  void _toggle(int pos) {
    if (widget.locked) return;
    Sfx.tap();
    setState(() {
      if (placed.contains(pos)) {
        placed.remove(pos);
      } else {
        placed.add(pos);
      }
    });
    widget.ctrl.update(ready: placed.length == shuffled.length, check: _verdict);
  }

  Widget _step(String text, {String? number, required Color border, required Color bg, VoidCallback? onTap}) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 9),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: border, width: 2), boxShadow: [BoxShadow(color: border.withValues(alpha: .6), offset: const Offset(0, 3))]),
          child: Row(children: [
            if (number != null)
              Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(color: border, shape: BoxShape.circle), child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
            if (number != null) const SizedBox(width: 10),
            Expanded(child: Text(bidiMath(text), style: const TextStyle(color: GC.ink, fontSize: 15.5, fontWeight: FontWeight.w700, height: 1.45))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final remaining = [for (var p = 0; p < shuffled.length; p++) if (!placed.contains(p)) p];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('ترتيبك', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w900, fontSize: 13)),
      const SizedBox(height: 7),
      if (placed.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(color: GC.mint, borderRadius: BorderRadius.circular(16), border: Border.all(color: GC.line)),
          child: const Text('اختر أول خطوة من الأسفل', textAlign: TextAlign.center, style: TextStyle(color: GC.muted, fontWeight: FontWeight.w700)),
        ),
      ...List.generate(placed.length, (i) {
        final pos = placed[i];
        var border = GC.teal;
        var bg = GC.paper;
        if (widget.locked) {
          final ok = shuffled[pos] == i;
          border = ok ? GC.green : GC.red;
          bg = ok ? GC.paleGreen : GC.paleRed;
        }
        return _step(widget.q.items[shuffled[pos]], number: '${i + 1}', border: border, bg: bg, onTap: () => _toggle(pos));
      }),
      if (remaining.isNotEmpty) ...[
        const SizedBox(height: 8),
        const Text('الخطوات المتاحة', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w900, fontSize: 13)),
        const SizedBox(height: 7),
        ...remaining.map((pos) => _step(widget.q.items[shuffled[pos]], border: GC.line, bg: GC.paper, onTap: () => _toggle(pos))),
      ],
    ]);
  }
}

// ───────────────────────── توصيل ─────────────────────────

class _MatchView extends StatefulWidget {
  final GameQuestion q;
  final QController ctrl;
  final bool locked;
  const _MatchView({required this.q, required this.ctrl, required this.locked});

  @override
  State<_MatchView> createState() => _MatchViewState();
}

class _MatchViewState extends State<_MatchView> {
  static const palette = [Color(0xFF3F7FB0), Color(0xFFE0802F), Color(0xFF8A5FB0), Color(0xFF2EA66B)];
  late final List<int> leftOrder;
  final Map<int, int> matched = {}; // يمين → يسار (الفهرس الأصلي)
  int? selRight;

  @override
  void initState() {
    super.initState();
    final r = math.Random(widget.q.prompt.hashCode);
    leftOrder = List.generate(widget.q.pairs.length, (i) => i)..shuffle(r);
  }

  Verdict _verdict() {
    for (final e in matched.entries) {
      if (e.key != e.value) return Verdict.wrong;
    }
    return Verdict.correct;
  }

  void _tapRight(int i) {
    if (widget.locked) return;
    Sfx.tap();
    setState(() {
      if (matched.containsKey(i)) {
        matched.remove(i);
        selRight = i;
      } else {
        selRight = selRight == i ? null : i;
      }
    });
    _notify();
  }

  void _tapLeft(int li) {
    if (widget.locked) return;
    Sfx.tap();
    setState(() {
      final owner = matched.entries.where((e) => e.value == li).map((e) => e.key).toList();
      if (owner.isNotEmpty && selRight == null) {
        matched.remove(owner.first);
        selRight = owner.first;
        return;
      }
      if (selRight == null) return;
      for (final o in owner) {
        matched.remove(o);
      }
      matched[selRight!] = li;
      selRight = null;
    });
    _notify();
  }

  void _notify() => widget.ctrl.update(ready: matched.length == widget.q.pairs.length, check: _verdict);

  Widget _cell(String text, {Color? border, bool selected = false, required VoidCallback onTap}) {
    final c = border ?? GC.line;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 62),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: border != null ? c.withValues(alpha: .12) : (selected ? GC.mint : GC.paper),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? GC.teal : c, width: 2.5),
        ),
        child: Text(bidiMath(text), textAlign: TextAlign.center, style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w800, fontSize: 14.5, height: 1.35)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pairs = widget.q.pairs;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(
          children: List.generate(pairs.length, (i) {
            Color? b;
            if (matched.containsKey(i)) b = palette[i % palette.length];
            if (widget.locked && matched.containsKey(i)) b = matched[i] == i ? GC.green : GC.red;
            return _cell(pairs[i][0], border: b, selected: selRight == i, onTap: () => _tapRight(i));
          }),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          children: leftOrder.map((li) {
            final owners = matched.entries.where((e) => e.value == li).map((e) => e.key).toList();
            Color? b;
            if (owners.isNotEmpty) b = palette[owners.first % palette.length];
            if (widget.locked && owners.isNotEmpty) b = owners.first == li ? GC.green : GC.red;
            return _cell(pairs[li][1], border: b, onTap: () => _tapLeft(li));
          }).toList(),
        ),
      ),
    ]);
  }
}
