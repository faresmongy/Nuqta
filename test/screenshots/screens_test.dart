import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/game/core/game_store.dart';
import 'package:nuqta_learning/game/core/model.dart';
import 'package:nuqta_learning/game/core/session.dart';
import 'package:nuqta_learning/game/ui/lesson_intro.dart';
import 'package:nuqta_learning/game/ui/map_screen.dart';
import 'package:nuqta_learning/game/ui/practice_screen.dart';
import 'package:nuqta_learning/game/ui/result_screen.dart';
import 'package:nuqta_learning/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// لقطات شاشة حقيقية: تُرسم من شجرة الواجهة نفسها التي يراها اللاعب،
/// بمقاس هاتف 360×640 وبنسبة 2×، وبخط التطبيق الحقيقي.
///
/// لا تعمل هذه الاختبارات في `flutter test` العادي (تُتخطّى) لأنها تقارن
/// صورًا مرسومة على هذا الجهاز. لتوليدها: `NUQTA_SCREENSHOTS=1 flutter test
/// test/screenshots --update-goldens`.
final bool regenerate = Platform.environment['NUQTA_SCREENSHOTS'] == '1';

Future<void> _loadFamily(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var added = false;
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
    added = true;
  }
  if (added) await loader.load();
}

Future<void> loadFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  await _loadFamily('Tajawal', const [
    'assets/fonts/Tajawal-Regular.ttf',
    'assets/fonts/Tajawal-Medium.ttf',
    'assets/fonts/Tajawal-Bold.ttf',
    'assets/fonts/Tajawal-ExtraBold.ttf',
    'assets/fonts/Tajawal-Black.ttf',
  ]);
  // أيقونات Material تأتي من حزمة Flutter نفسها.
  if (flutterRoot != null) {
    await _loadFamily('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  }
  // خط الإيموجي: يوجد على أجهزة أندرويد، وهنا نحمّله من الملف لو كان موجودًا.
  await _loadFamily('NotoEmoji', ['/tmp/NotoEmoji.ttf']);
}

Widget wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Tajawal', useMaterial3: true, fontFamilyFallback: const ['NotoEmoji']),
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    );

void usePhone(WidgetTester tester) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(720, 1280);
  addTearDown(tester.view.reset);
}

Future<void> boot({int xp = 260, int stars = 3}) async {
  SharedPreferences.setMockInitialValues({
    'faris_xp': xp,
    'faris_stars': [for (var i = 0; i < 16; i++) i < stars ? '3' : (i == stars ? '1' : '0')],
    'g_onboarded': true,
    'g_name': 'فارس',
    'g_gems': 120,
    'g_streak': 4,
    'g_best_streak': 6,
  });
  await ProgressStore.instance.load();
  await GameStore.instance.load();
  GameStore.instance.now = () => DateTime(2026, 12, 23, 10);
}

PracticeConfig single(GameQuestion q, {SessionKind kind = SessionKind.lesson}) => PracticeConfig(
      kind: kind,
      title: 'التناسب',
      lessonIndex: 0,
      lives: 0,
      questions: [q],
    );

void main() {
  setUpAll(loadFonts);

  testWidgets('لقطة: خريطة الرحلة', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    await tester.pumpWidget(wrap(const AdventureScreen()));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/01-map.png'));
  });

  testWidgets('لقطة: شرح الدرس', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    await tester.pumpWidget(wrap(const LessonIntroScreen(lessonIndex: 0)));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/02-lesson.png'));
  });

  testWidgets('لقطة: سؤال اختيار من متعدد', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    final q = choiceQ(Rng(7), 'أي نسبة تكافئ النسبة 2 : 5 ؟', '6 : 15', ['5 : 8', '2 : 15', '6 : 5'],
        hint: 'اضرب حدّي النسبة في العدد نفسه.', expl: '2 × 3 = 6 و 5 × 3 = 15.');
    await tester.pumpWidget(wrap(PracticeScreen(config: single(q))));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/03-choice.png'));
  });

  testWidgets('لقطة: سؤال صح أم خطأ', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    final q = tfQ('النسبتان 2/3 و 4/6 تكوّنان تناسبًا.', true, hint: 'قارن حاصلَي الضرب التبادلي.', expl: '2 × 6 = 12 و 3 × 4 = 12.');
    await tester.pumpWidget(wrap(PracticeScreen(config: single(q))));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/04-truefalse.png'));
  });

  testWidgets('لقطة: سؤال كتابة', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    final q = inputQ('أوجد قيمة س في التناسب:  س/5 = 12/15', '4', hint: 'استخدم الضرب التبادلي.', expl: '15س = 60، إذن س = 4.');
    await tester.pumpWidget(wrap(PracticeScreen(config: single(q))));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/05-input.png'));
  });

  testWidgets('لقطة: سؤال ترتيب', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    final q = orderQ('رتّب خطوات الحل بالترتيب الصحيح (التناسب)', [
      'نكتب التناسب من المعطيات',
      'نضرب تبادليًا',
      'نحل المعادلة الناتجة',
      'نتحقق من الناتج',
    ], hint: 'ابدأ بما يُعطى.', expl: 'الترتيب الصحيح يبدأ بالكتابة وينتهي بالتحقق.');
    await tester.pumpWidget(wrap(PracticeScreen(config: single(q))));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/06-order.png'));
  });

  testWidgets('لقطة: سؤال توصيل', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    final q = matchQ('وصّل كل عنصر بما يناسبه', [
      ['س + 6 = 10', 'س = 4'],
      ['3س = 21', 'س = 7'],
      ['2س + 1 = 9', 'س = 4'],
      ['س - 3 = -2', 'س = 1'],
    ], hint: 'ابدأ بالأزواج التي تعرفها.', expl: 'راجع الأزواج الصحيحة.');
    await tester.pumpWidget(wrap(PracticeScreen(config: single(q))));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/07-match.png'));
  });

  testWidgets('لقطة: شاشة النتيجة', skip: !regenerate, (tester) async {
    usePhone(tester);
    await boot();
    const summary = SessionSummary(
      kind: SessionKind.lesson,
      lessonIndex: 0,
      records: [
        AnswerRecord('0:0:1', 0, true),
        AnswerRecord('0:1:2', 0, true),
        AnswerRecord('0:2:3', 0, true),
        AnswerRecord('0:3:4', 0, true),
        AnswerRecord('0:4:5', 0, true),
      ],
      maxCombo: 5,
      won: true,
    );
    const outcome = SessionOutcome(xp: 95, gems: 14, stars: 3, leveledUp: true, newLevel: 3, streak: 4, streakIncreased: true, firstClear: true);
    await tester.pumpWidget(wrap(const ResultScreen(summary: summary, outcome: outcome, config: PracticeConfig(kind: SessionKind.lesson, title: 'التناسب', questions: []))));
    await tester.pump(const Duration(milliseconds: 700));
    // نُقدّم الزمن على خطوات حتى تكتمل حركة النجوم الثلاثة قبل اللقطة.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/screenshots/08-result.png'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
