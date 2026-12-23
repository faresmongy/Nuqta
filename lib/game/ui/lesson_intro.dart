import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/curriculum.dart';
import '../../models/learning_models.dart';
import '../../utils/bidi.dart';
import '../../widgets/math_visual_lab.dart' show MathVisualLab;
import '../core/game_store.dart';
import '../core/model.dart';
import '../core/question_source.dart';
import 'error_view.dart';
import 'fx.dart';
import 'launchers.dart';
import '../core/answer_checker.dart';
import 'question_views.dart';

class LessonIntroScreen extends StatefulWidget {
  final int lessonIndex;
  /// عند true يُعرض الشرح للمراجعة فقط دون زر بدء التحدي.
  final bool reviewOnly;
  final QuestionSource source;
  const LessonIntroScreen({
    super.key,
    required this.lessonIndex,
    this.reviewOnly = false,
    this.source = const BankQuestionSource(),
  });

  @override
  State<LessonIntroScreen> createState() => _LessonIntroScreenState();
}

class _LessonIntroScreenState extends State<LessonIntroScreen> {
  static const int pageCount = 5;
  final store = GameStore.instance;
  final QController ctrl = QController();
  int page = 0;
  int revealed = 1;
  bool exampleShown = false;
  Verdict? checkVerdict;
  int checkKey = 0;
  late GameQuestion checkQ = _pickCheck();

  MathLesson get lesson => allLessons[widget.lessonIndex];
  Color get accent => GC.world(unitOfLesson(widget.lessonIndex));

  GameQuestion _pickCheck() {
    final r = Random();
    for (var i = 0; i < 30; i++) {
      final q = widget.source.randomGenerated(widget.lessonIndex, r, maxLevel: 1);
      if (q.isQuick) return q;
    }
    return widget.source.fixed(widget.lessonIndex, 0);
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  bool get canContinue {
    if (page == 3) return revealed >= lesson.steps.length;
    if (page == 4) return checkVerdict != null;
    return true;
  }

  String get nextLabel {
    if (page == 3 && revealed < lesson.steps.length) return 'الخطوة التالية';
    if (page == 4) return widget.reviewOnly ? 'تمّت المراجعة' : 'ابدأ التحدّي';
    return 'كمّل';
  }

  void _next() {
    if (page == 3 && revealed < lesson.steps.length) {
      setState(() => revealed++);
      return;
    }
    if (page < pageCount - 1) {
      setState(() => page++);
      return;
    }
    if (widget.reviewOnly) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(gameRoute(lessonPracticeScreen(widget.lessonIndex)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex < 0 || widget.lessonIndex >= allLessons.length) {
      return ErrorView(
        title: 'الدرس مش موجود',
        message: 'الدرس اللي بتحاول تفتحه مش موجود في المنهج. ارجع للخريطة واختار درس تاني.',
        actionLabel: 'رجوع',
        onAction: () => Navigator.of(context).maybePop(),
      );
    }
    final bottomEnabled = canContinue || (page == 3 && revealed < lesson.steps.length);
    return Scaffold(
      backgroundColor: GC.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 16, 4),
            child: Row(children: [
              IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded, color: GC.muted, size: 28)),
              Expanded(
                child: Row(
                  children: List.generate(
                    pageCount,
                    (i) => Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(color: i <= page ? accent : GC.line, borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: SlideTransition(position: Tween<Offset>(begin: const Offset(.05, 0), end: Offset.zero).animate(anim), child: child)),
              child: KeyedSubtree(key: ValueKey('p$page'), child: _pageBody()),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: const BoxDecoration(color: GC.paper, border: Border(top: BorderSide(color: GC.line))),
            child: Row(children: [
              if (page > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: ChunkyButton(label: 'السابق', onTap: () => setState(() => page--), expanded: false, color: GC.mint, textColor: GC.teal, fontSize: 15),
                ),
              Expanded(child: ChunkyButton(label: nextLabel, onTap: bottomEnabled ? _next : null, color: page == 4 ? accent : GC.orange, textColor: page == 4 ? Colors.white : GC.petrol, icon: page == 4 && !widget.reviewOnly ? Icons.rocket_launch_rounded : null)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _pageBody() {
    switch (page) {
      case 0:
        return _story();
      case 1:
        return _lab();
      case 2:
        return _concept();
      case 3:
        return _steps();
      default:
        return _check();
    }
  }

  Widget _title(String kicker, String title) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(kicker, style: TextStyle(color: accent, fontWeight: FontWeight.w900, fontSize: 13)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(color: GC.ink, fontSize: 26, fontWeight: FontWeight.w900)),
      ]);

  Widget _story() => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
        _title('الدرس ${bidiMath(lesson.id)} • صفحة ${lesson.bookPage}', lesson.title),
        const SizedBox(height: 18),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Mascot(size: 110, mood: Mood.think, colorIndex: store.colorIndex, hatIndex: store.hatIndex),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: GC.paper, borderRadius: const BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22), bottomRight: Radius.circular(22), bottomLeft: Radius.circular(4)), border: Border.all(color: GC.line, width: 2)),
              child: Text(bidiMath(lesson.hook), style: const TextStyle(color: GC.ink, fontSize: 16.5, fontWeight: FontWeight.w800, height: 1.6)),
            ),
          ),
        ]),
        const SizedBox(height: 22),
        const Text('هتتعلّم إيه في الدرس ده؟', style: TextStyle(color: GC.petrol, fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        ...lesson.objectives.map((o) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: accent.withValues(alpha: .08), borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Icon(Icons.check_circle_rounded, color: accent, size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(bidiMath(o), style: const TextStyle(color: GC.ink, fontWeight: FontWeight.w700, height: 1.4))),
              ]),
            )),
      ]);

  Widget _lab() => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
        _title('جرّب بإيدك', 'المختبر التفاعلي'),
        const SizedBox(height: 6),
        const Text('حرّك الأدوات ولاحظ إيه اللي بيتغيّر. الاكتشاف بإيدك أحلى من الحفظ!', style: TextStyle(color: GC.muted, height: 1.5)),
        const SizedBox(height: 14),
        MathVisualLab(type: lesson.visualType),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: GC.paleOrange, borderRadius: BorderRadius.circular(18)),
          child: const Row(children: [
            Icon(Icons.tips_and_updates_rounded, color: GC.orange),
            SizedBox(width: 10),
            Expanded(child: Text('جرّب أكتر من قيمة وشوف النمط. هتحتاجه في الأسئلة!', style: TextStyle(color: GC.ink, fontWeight: FontWeight.w700))),
          ]),
        ),
      ]);

  Widget _concept() => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
        _title('الفكرة', 'القاعدة ببساطة'),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(22), border: Border.all(color: GC.line, width: 2)),
          child: Text(bidiMath(lesson.concept), style: const TextStyle(color: GC.ink, fontSize: 16.5, height: 1.8, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: GC.petrol, borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('القانون', style: TextStyle(color: GC.gold, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(bidiMath(lesson.formula), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, height: 1.6)),
          ]),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => exampleShown = !exampleShown),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: exampleShown ? GC.paleGreen : GC.mint, borderRadius: BorderRadius.circular(22), border: Border.all(color: exampleShown ? GC.green : GC.line, width: 2)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.lightbulb_rounded, color: GC.teal),
                const SizedBox(width: 8),
                Expanded(child: Text(exampleShown ? 'مثال محلول' : 'المس لتشاهد مثالًا محلولًا', style: const TextStyle(color: GC.teal, fontWeight: FontWeight.w900, fontSize: 16))),
                Icon(exampleShown ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: GC.teal),
              ]),
              if (exampleShown) ...[
                const SizedBox(height: 10),
                Text(bidiMath(lesson.example), style: const TextStyle(color: GC.ink, fontSize: 16, height: 1.8, fontWeight: FontWeight.w700)),
              ],
            ]),
          ),
        ),
      ]);

  Widget _steps() => ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
        _title('خطوة خطوة', 'إزاي نحلّها؟'),
        const SizedBox(height: 14),
        ...List.generate(revealed.clamp(0, lesson.steps.length).toInt(), (i) {
          final latest = i == revealed - 1;
          return TweenAnimationBuilder<double>(
            key: ValueKey('s$i'),
            tween: Tween<double>(begin: latest ? 0 : 1, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (context, v, child) => Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: Transform.translate(offset: Offset(0, (1 - v) * 20), child: child)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: GC.paper, borderRadius: BorderRadius.circular(18), border: Border.all(color: latest ? accent : GC.line, width: 2)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 32, height: 32, alignment: Alignment.center, decoration: BoxDecoration(color: accent, shape: BoxShape.circle), child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                const SizedBox(width: 12),
                Expanded(child: Text(bidiMath(lesson.steps[i]), style: const TextStyle(color: GC.ink, fontSize: 16, fontWeight: FontWeight.w700, height: 1.6))),
              ]),
            ),
          );
        }),
        if (revealed < lesson.steps.length)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              Mascot(size: 54, mood: Mood.think, colorIndex: store.colorIndex, hatIndex: store.hatIndex),
              const SizedBox(width: 8),
              const Expanded(child: Text('اضغط «الخطوة التالية» لتكتشف باقي الحل', style: TextStyle(color: GC.muted, fontWeight: FontWeight.w700))),
            ]),
          ),
      ]);

  Widget _check() {
    final answered = checkVerdict != null;
    final ok = checkVerdict == Verdict.correct;
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
      _title('اختبر فهمك', 'سؤال سريع قبل التحدّي'),
      const SizedBox(height: 14),
      QuestionView(
        key: ValueKey('c$checkKey'),
        q: checkQ,
        ctrl: ctrl,
        locked: answered,
        hintUsed: false,
        instant: true,
        accent: accent,
        onInstant: (v) {
          setState(() => checkVerdict = v);
          if (v == Verdict.correct) {
            Sfx.correct();
          } else {
            Sfx.wrong();
          }
        },
      ),
      if (answered)
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: ok ? GC.paleGreen : GC.paleRed, borderRadius: BorderRadius.circular(18), border: Border.all(color: ok ? GC.green : GC.red)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ok ? 'برافو! فاهم الفكرة 👏' : 'مش مشكلة! خد بالك من التفسير:', style: TextStyle(color: ok ? GC.green : GC.red, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 6),
            Text(bidiMath(checkQ.explanation), style: const TextStyle(color: GC.ink, height: 1.6, fontWeight: FontWeight.w600)),
            if (!ok)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ChunkyButton(
                  label: 'جرّب سؤالًا آخر',
                  height: 44,
                  fontSize: 14,
                  color: GC.mint,
                  textColor: GC.teal,
                  onTap: () => setState(() {
                    checkQ = _pickCheck();
                    checkVerdict = null;
                    checkKey++;
                  }),
                ),
              ),
          ]),
        ),
    ]);
  }
}
