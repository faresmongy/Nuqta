import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'game/core/game_store.dart';
import 'game/ui/fx.dart' show gameRoute;
import 'game/ui/error_view.dart';
import 'game/ui/game_shell.dart';
import 'game/ui/onboarding_screen.dart';
import 'services/progress_store.dart';

const Color pageBg = Color(0xFFF4F8F6);
const Color paper = Color(0xFFFFFFFF);
const Color petrol = Color(0xFF073F42);
const Color petrolLight = Color(0xFF0D6963);
const Color teal = Color(0xFF168A80);
const Color orange = Color(0xFFFF8A45);
const Color ink = Color(0xFF173C3A);
const Color muted = Color(0xFF758A87);
const Color line = Color(0xFFE4ECE8);
const Color mint = Color(0xFFE6F4F0);
const Color paleOrange = Color(0xFFFFF0E6);

final ProgressStore progressStore = ProgressStore.instance;

/// يحمّل الحالة المحفوظة. يعيد null عند النجاح، أو رسالة تشرح ما فشل.
Future<String?> loadSavedState() async {
  try {
    await progressStore.load();
    await GameStore.instance.load();
    return null;
  } catch (error, stack) {
    // لا نبلع الخطأ: نسجّله ونعرضه للاعب، مع طريق للخروج من الحالة التالفة.
    debugPrint('Nuqta: could not load saved progress: $error');
    FlutterError.reportError(FlutterErrorDetails(
      exception: error,
      stack: stack,
      library: 'nuqta startup',
      context: ErrorDescription('while loading saved progress'),
    ));
    return 'تعذّر تحميل تقدّمك المحفوظ من الجهاز. جرّب تحميله تاني، أو ابدأ من غير التقدّم القديم.';
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final startupError = await loadSavedState();
  runApp(NuqtaApp(startupError: startupError));
}

class NuqtaApp extends StatelessWidget {
  final String? startupError;
  const NuqtaApp({super.key, this.startupError});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: petrol,
      brightness: Brightness.light,
      surface: paper,
    ).copyWith(
      primary: petrol,
      secondary: orange,
      tertiary: teal,
      surface: paper,
      onSurface: ink,
    );

    return MaterialApp(
      title: 'نُقطة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: scheme,
        scaffoldBackgroundColor: pageBg,
        fontFamily: 'Tajawal',
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBg,
          foregroundColor: ink,
          centerTitle: true,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: 'Tajawal',
            color: ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontFamily: 'Tajawal', color: ink, fontWeight: FontWeight.w900),
          headlineMedium: TextStyle(fontFamily: 'Tajawal', color: ink, fontWeight: FontWeight.w900),
          titleLarge: TextStyle(fontFamily: 'Tajawal', color: ink, fontWeight: FontWeight.w900),
          bodyLarge: TextStyle(fontFamily: 'Tajawal', color: ink, height: 1.5),
          bodyMedium: TextStyle(fontFamily: 'Tajawal', color: muted, height: 1.5),
          labelLarge: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.w800),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: paper,
          indicatorColor: mint,
          elevation: 0,
          height: 70,
          labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 11,
                fontWeight: states.contains(WidgetState.selected) ? FontWeight.w900 : FontWeight.w600,
                color: states.contains(WidgetState.selected) ? petrol : muted,
              )),
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: orange,
          inactiveTrackColor: Color(0xFFE8EDEA),
          thumbColor: petrol,
          overlayColor: Color(0x22FF8A45),
        ),
      ),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: .9,
        maxScaleFactor: 1.25,
        child: child ?? const SizedBox.shrink(),
      ),
      home: startupError == null ? const NuqtaSplash() : StartupErrorScreen(message: startupError!),
    );
  }
}

Route<T> appRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, animation, __) => page,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      transitionsBuilder: (_, animation, __, child) {
        final eased = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: eased,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .035), end: Offset.zero).animate(eased),
            child: child,
          ),
        );
      },
    );

class NuqtaSplash extends StatefulWidget {
  const NuqtaSplash({super.key});
  @override
  State<NuqtaSplash> createState() => _NuqtaSplashState();
}

class _NuqtaSplashState extends State<NuqtaSplash> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  )..forward();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1750), () {
      if (mounted) Navigator.of(context).pushReplacement(appRoute(const _Entry()));
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF0E6660), petrol, Color(0xFF032B2E)],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(top: 90, left: -55, child: _GlowOrb(size: 180, color: orange)),
              const Positioned(bottom: 110, right: -60, child: _GlowOrb(size: 210, color: teal)),
              Center(
                child: FadeTransition(
                  opacity: controller,
                  child: ScaleTransition(
                    scale: CurvedAnimation(parent: controller, curve: Curves.elasticOut),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BrandImage(size: 148, dark: true),
                        const SizedBox(height: 20),
                        const Text('نُقطة', style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 3),
                        const Text('كل فكرة تبدأ بنقطة', style: TextStyle(color: Color(0xFFFFBD91), fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowOrb({required this.size, required this.color});
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: .08), boxShadow: [BoxShadow(color: color.withValues(alpha: .16), blurRadius: 70, spreadRadius: 22)]),
        ),
      );
}

/// يعرض شاشة الترحيب أول مرة ثم الشاشة الرئيسية للعبة.
class _Entry extends StatelessWidget {
  const _Entry();

  @override
  Widget build(BuildContext context) {
    if (GameStore.instance.onboarded) return const GameShell();
    return OnboardingScreen(onDone: () => Navigator.of(context).pushReplacement(gameRoute(const GameShell())));
  }
}

class _BrandImage extends StatelessWidget {
  final double size;
  final bool dark;
  const _BrandImage({required this.size, this.dark = false});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(size * .25), boxShadow: [BoxShadow(color: (dark ? orange : petrol).withValues(alpha: .14), blurRadius: 18, offset: const Offset(0, 7))]),
        clipBehavior: Clip.antiAlias,
        child: Image.asset('assets/images/nuqta_icon.png', fit: BoxFit.cover),
      );
}

/// تظهر لو فشل تحميل الحالة المحفوظة: تشرح المشكلة، وتسمح بإعادة المحاولة
/// أو بالبدء من تقدّم جديد بدل أن يتوقف التطبيق.
class StartupErrorScreen extends StatefulWidget {
  final String message;
  const StartupErrorScreen({super.key, required this.message});

  @override
  State<StartupErrorScreen> createState() => _StartupErrorScreenState();
}

class _StartupErrorScreenState extends State<StartupErrorScreen> {
  bool busy = false;

  Future<void> _retry() async {
    if (busy) return;
    setState(() => busy = true);
    final error = await loadSavedState();
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pushReplacement(appRoute(const NuqtaSplash()));
      return;
    }
    setState(() => busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _startFresh() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await progressStore.reset();
      await GameStore.instance.reset();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(appRoute(const NuqtaSplash()));
    } catch (error) {
      debugPrint('Nuqta: could not reset saved progress: $error');
      if (!mounted) return;
      setState(() => busy = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر مسح البيانات المحفوظة. جرّب تقفل التطبيق وتفتحه تاني.')));
    }
  }

  @override
  Widget build(BuildContext context) => ErrorView(
        title: 'تعذّر تحميل التقدّم',
        message: widget.message,
        icon: Icons.save_outlined,
        actionLabel: busy ? 'بيحاول...' : 'حاول تاني',
        onAction: _retry,
        secondaryLabel: 'ابدأ من غير التقدّم القديم',
        onSecondary: _startFresh,
      );
}
