import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/game/core/game_store.dart';
import 'package:nuqta_learning/game/core/model.dart';
import 'package:nuqta_learning/game/core/session.dart';
import 'package:nuqta_learning/game/ui/lesson_intro.dart';
import 'package:nuqta_learning/game/ui/map_screen.dart';
import 'package:nuqta_learning/game/ui/practice_screen.dart';
import 'package:nuqta_learning/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// شاشتان بحجمين مختلفين: هاتف صغير ولوح.
const Size phone = Size(360, 640);
const Size tablet = Size(800, 1280);

Widget wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    );

Future<void> boot({int xp = 0}) async {
  SharedPreferences.setMockInitialValues({'faris_xp': xp});
  await ProgressStore.instance.load();
  await GameStore.instance.load();
  GameStore.instance.now = () => DateTime(2026, 12, 23, 10);
}

void useSize(WidgetTester tester, Size logical) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = logical * 2;
  addTearDown(tester.view.reset);
}

PracticeConfig oneChoiceConfig() => PracticeConfig(
      kind: SessionKind.lesson,
      title: 'التناسب',
      lessonIndex: 0,
      lives: 0,
      questions: [
        choiceQ(Rng(3), 'ما ناتج 2 + 2؟', '4', ['3', '5', '6'], hint: 'اجمع.', expl: '2 + 2 = 4.'),
      ],
    );

void main() {
  for (final entry in {'هاتف': phone, 'لوح': tablet}.entries) {
    group(entry.key, () {
      testWidgets('شاشة الخريطة تُعرض بلا أخطاء', (tester) async {
        useSize(tester, entry.value);
        await boot(xp: 120);
        await tester.pumpWidget(wrap(const AdventureScreen()));
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.textContaining('المستوى'), findsWidgets);
      });

      testWidgets('شرح الدرس يُعرض بلا أخطاء', (tester) async {
        useSize(tester, entry.value);
        await boot();
        await tester.pumpWidget(wrap(const LessonIntroScreen(lessonIndex: 0)));
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.textContaining('التناسب'), findsWidgets);
      });

      testWidgets('الإجابة الصحيحة تُقبل ثم ننتقل للسؤال التالي', (tester) async {
        useSize(tester, entry.value);
        await boot();
        await tester.pumpWidget(wrap(PracticeScreen(config: oneChoiceConfig())));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.textContaining('ما ناتج'), findsOneWidget);

        // النص المعروض يمر عبر bidiMath فيُلفّ الرقم بعزل اتجاه.
        await tester.tap(find.text('\u20664\u2069'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('تحقّق'));
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        expect(find.text('كمّل'), findsOneWidget);

        await tester.tap(find.text('كمّل'));
        // شاشة النتيجة فيها حركات متكررة، فنستخدم pump بمدة محددة لا pumpAndSettle.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        expect(find.textContaining('خبرة'), findsWidgets);

        // نُفرغ الشجرة ثم نترك مؤقتات شاشة النتيجة تنتهي قبل إغلاق الاختبار.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 3));
      });

      testWidgets('درس غير موجود يعرض رسالة بدل الانهيار', (tester) async {
        useSize(tester, entry.value);
        await boot();
        await tester.pumpWidget(wrap(const LessonIntroScreen(lessonIndex: 99)));
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        expect(find.text('الدرس مش موجود'), findsOneWidget);
      });
    });
  }
}
