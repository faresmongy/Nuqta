# نُقطة | كل فكرة تبدأ بنقطة

An offline Arabic maths game for first-year preparatory students, built with Flutter and Dart.

- 16 lessons over the first-term curriculum, on an adventure map with 4 worlds and a boss fight at the end of each
- 132 question generators, plus 192 fixed questions (80 written from the book, 80 true/false, 16 ordering, 16 matching), in five question types
- Interactive maths labs, a daily challenge, a mistake lab, a one-minute race, badges and a shop
- Runs fully offline: no internet permission, no ads, no tracking

**Stack:** Flutter, Dart, shared_preferences, Arabic RTL.
**Build:** `flutter pub get`, `flutter test`, `flutter build apk --release`.

## هل يعمل التطبيق بدون إنترنت؟

نعم، النسخة الحالية تعمل بالكامل بدون اتصال بالإنترنت:

- لا يوجد إذن `INTERNET` في `android/app/src/main/AndroidManifest.xml`.
- لا يوجد أي كود شبكة في `lib/` (لا `package:http`، ولا `dart:io`، ولا أي طلب API).
- كل الأسئلة تُولَّد داخل التطبيق، وكل التقدّم (الخبرة والنجوم والجواهر) محفوظ محليًا عبر `shared_preferences`.
- الخط والأيقونة مضمّنان في `assets/`، والمؤثرات الصوتية مجرد اهتزاز من النظام (`HapticFeedback`).

ملاحظة واحدة: نسخة التصحيح (debug) تضيف إذن `INTERNET` من Flutter نفسها لأجل إعادة التحميل الساخن، لكن التطبيق لا يستخدمه. نسخة الإصدار (`flutter build apk --release`) لا تطلبه.

## ما هو التطبيق؟

لعبة تعليمية عربية لتعلّم رياضيات الصف الأول الإعدادي (الفصل الدراسي الأول)،
مكتوبة بـ Flutter. اللاعب يمشي على خريطة من 4 عوالم و16 درسًا، يشرح كل درس
قبل أن يلعبه، ثم يحل أسئلة من خمسة أنواع (اختيار، صح/خطأ، كتابة، ترتيب،
توصيل). الأسئلة تُولَّد داخل التطبيق من 132 مولّدًا، ومعها 192 سؤالًا ثابتًا
(منها 80 سؤالًا مكتوبًا من الكتاب)،
والخبرة والنجوم والجواهر تُحفظ على الجهاز.

**حالة المشروع بصراحة:** هذا مشروع طالب (فارس منجي)، وليس منتجًا تجاريًا
منشورًا. الكود مكتوب للتعلم وللاستخدام الشخصي، والمحتوى الرياضي لم يُراجع من
معلم مادة، والتطبيق غير منشور على Google Play. من يقرأ الكود سيجد مشروعًا
صغيرًا واضح البنية، لا منتجًا بمستوى شركة.

## المتطلبات والتشغيل

المتطلبات:

- **للتشغيل:** Flutter 3.35 أو أحدث (Dart 3.9) على ويندوز أو لينكس أو ماك.
- **لبناء APK:** Android SDK (platform 35 وbuild-tools 35) وJDK 17.
- **للتثبيت على جهاز:** أندرويد 7.0 (API 24) أو أحدث — وهي قيمة
  `flutter.minSdkVersion` في Flutter 3.35، والتطبيق يستخدمها كما هي.

```bash
git clone https://github.com/faresmongy/Nuqta.git
cd Nuqta
flutter pub get
flutter test          # 86 اختبارًا (و8 لقطات شاشة تُتخطّى افتراضيًا)
flutter run           # على جهاز أو محاكي متصل
```

## بناء APK

```bash
flutter build apk --debug     # للاستخدام الشخصي والتجربة
flutter build apk --release   # للإصدار (يحتاج مفتاح توقيع للإصدار النهائي)
```

الناتج في `build/app/outputs/flutter-apk/`. ملف الـAPK غير مرفوع إلى المستودع
لأنه ناتج بناء، وطريقة بنائه موثّقة هنا بدلًا من حفظه في git.

### الإصدار الموقّع

أحدث نسخة موقّعة بمفتاح إصدار خاص بالمشروع منشورة هنا:

**<https://github.com/faresmongy/Nuqta/releases/latest>**

البناء يجري آليًا على GitHub عند إنشاء وسم `v*`، والخطوة نفسها تتحقق من التوقيع
بـ`apksigner` قبل النشر.

### تثبيت الـAPK على جهاز أندرويد

1. نزّل ملف `nuqta-v2.0.0.apk` من صفحة الإصدارات.
2. افتح الملف؛ سيسأل أندرويد عن السماح بالتثبيت من هذا المصدر، واسمح به
   (الإعداد: «تثبيت تطبيقات غير معروفة»).
3. بعد التثبيت يعمل التطبيق بدون إنترنت نهائيًا.
4. التحديثات القادمة تُثبَّت فوق النسخة القديمة وتحتفظ بالتقدم، لأن معرّف
   الحزمة ومفتاح التوقيع ثابتان.

## لقطات الشاشة

لقطات حقيقية مرسومة من شجرة الواجهة نفسها التي يراها اللاعب، بمقاس هاتف
360×640، وبخط التطبيق. تُولَّد آليًا بأمر:

```bash
NUQTA_SCREENSHOTS=1 flutter test test/screenshots --update-goldens
```

<table>
<tr>
<td align="center"><img src="docs/screenshots/01-map.png" width="260" alt="خريطة الرحلة"><br>خريطة الرحلة</td>
<td align="center"><img src="docs/screenshots/02-lesson.png" width="260" alt="شرح الدرس"><br>شرح الدرس</td>
<td align="center"><img src="docs/screenshots/03-choice.png" width="260" alt="سؤال اختيار"><br>سؤال اختيار من متعدد</td>
</tr>
<tr>
<td align="center"><img src="docs/screenshots/04-truefalse.png" width="260" alt="صح أم خطأ"><br>صح أم خطأ</td>
<td align="center"><img src="docs/screenshots/05-input.png" width="260" alt="إجابة كتابية"><br>إجابة كتابية بلوحة الأرقام</td>
<td align="center"><img src="docs/screenshots/06-order.png" width="260" alt="ترتيب الخطوات"><br>ترتيب الخطوات</td>
</tr>
<tr>
<td align="center"><img src="docs/screenshots/07-match.png" width="260" alt="توصيل"><br>توصيل الأزواج</td>
<td align="center"><img src="docs/screenshots/08-result.png" width="260" alt="شاشة النتيجة"><br>شاشة النتيجة والمكافآت</td>
</tr>
</table>

لعبة Flutter عربية تفاعلية لتعلّم رياضيات الصف الأول الإعدادي – الفصل الدراسي الأول.

## النسخة 2.0.0 — تحويل التطبيق إلى لعبة تعليمية كاملة

التطبيق صار **رحلة ألعاب** بدل قائمة دروس. التفاصيل في `docs/GAME_DESIGN.md`. باختصار:

- **خريطة مغامرة** من 4 عوالم (الوحدات) و16 محطة (الدروس) ومعركة زعيم في نهاية كل عالم.
- **شرح تفاعلي لكل درس** قبل اللعب: قصة قصيرة، المختبر البصري، القاعدة والمثال، حل خطوة بخطوة، ثم سؤال فحص سريع.
- **بنك أسئلة ضخم**: 132 مولّد أسئلة متغيرة ينتج آلاف الأسئلة المختلفة + 192 سؤالًا ثابتًا (80 سؤالًا مكتوبًا، 80 صح/خطأ، 16 ترتيب خطوات، 16 توصيلًا).
- **5 أنواع أسئلة**: اختيار، صح/خطأ، كتابة بلوحة أرقام مخصصة، ترتيب خطوات، توصيل أزواج.
- **قواعد اللعب**: قلوب، سلسلة إجابات (كومبو)، تلميحات بالجواهر، إعادة السؤال المخطئ في آخر الجلسة، وتفسير فوري لكل خطأ.
- **أوضاع إضافية**: تحدّي يومي، سباق الدقيقة، معمل الأخطاء، تقوية نقاط الضعف، معارك الزعماء.
- **الحافز**: خبرة ومستويات، نجوم، جواهر، سلسلة أيام، 26 شارة، متجر للشخصية «نُقطة» (ألوان وإكسسوارات).
- **إتقان الدروس**: يُحسب لكل درس ويوجّه التحدي اليومي وتقوية الضعف.

الإبقاء على معرّف الحزمة ومفاتيح التخزين القديمة (`faris_xp` و`faris_best_stars`) فيُحدَّث التطبيق فوق النسخة المثبتة دون فقدان النجوم والخبرة.

### الاختبارات

`flutter test` يشغّل اختبارات جديدة: `question_bank_test.dart` (يبني آلاف الأسئلة ويتأكد من سلامتها وعدم تكرار الخيارات وصحة الإجابة)، و`game_store_test.dart` (المكافآت والسلسلة والأخطاء والمستويات).

## الهوية

- **اسم التطبيق الظاهر:** نُقطة، **الشعار:** كل فكرة تبدأ بنقطة
- **صاحب الفكرة والتطوير:** فارس منجي (يظهر في صفحة «عن نُقطة» فقط)
- **الخط:** Tajawal مضمّن محليًا. **الواجهة:** فاتحة ببترولي وتركواز وبرتقالي.
- **الأيقونة:** كتاب مفتوح ومحور إحداثي ونقطة مضيئة.

## المحتوى التعليمي

يتضمن التطبيق الوحدات الأربع والدروس الستة عشر حسب فهرس كتاب الطالب المرفق:

| الوحدة | الدروس |
|---|---|
| الأعداد والعمليات عليها | التناسب، تطبيقات النسبة والتناسب، المجموعات والعمليات عليها، العمليات على الأعداد الصحيحة، العمليات على الأعداد النسبية |
| الجبر | التعبيرات والصيغ الرياضية، المعادلات الخطية |
| الإحصاء | تنظيم البيانات، الوسط الحسابي، القطاعات الدائرية |
| الهندسة والقياس | أنواع الزوايا والعلاقات بين الزوايا، التوازي، المثلث، الأشكال الرباعية، المضلعات، الإحداثيات |

تحتوي قاعدة المحتوى على 80 سؤالًا تدريبيًا، مع تلميحات وتفسيرات للإجابات. كما تحتوي الدروس على أمثلة وأنشطة بصرية تفاعلية. المحتوى والأمثلة والأسئلة صيغت للتدريب على موضوعات الكتاب، ولا تمثل نقلًا حرفيًا لكل تدريباته أو بديلًا عن مراجعة مدرس المادة.

## التفاعل داخل الدروس

- أشرطة النسبة ومقياس الرسم.
- شكل فن للمجموعات.
- خط أعداد للأعداد الصحيحة.
- شرائط كسور.
- تغيير قيمة المتغير ورؤية الناتج.
- ميزان تفاعلي لفكرة المعادلة.
- أعمدة وقطاعات دائرية والوسط الحسابي.
- تغيير قياس الزاوية.
- استكشاف التوازي والمثلث والأشكال والمضلعات.
- سحب نقطة على المستوى الإحداثي.

## حفظ التقدم

يحفظ التطبيق محليًا نقاط الخبرة والنجوم وأفضل نتيجة لكل درس عبر `shared_preferences`. مفاتيح التخزين الحالية متوافقة مع نسخة «فارس رياضيات» السابقة حتى لا تضيع بيانات التقدم عند تحديث التطبيق فوق النسخة المثبتة بنفس معرّف الحزمة.

## البناء والتجربة على Windows

من داخل مجلد المشروع، افتح CMD أو PowerShell وشغّل الأوامر واحدًا واحدًا:

```cmd
flutter pub get
flutter test
flutter analyze --no-fatal-infos
flutter build apk --release
```

أو شغّل `prepare_and_build.bat`، فهو يستخدم `call` مع أوامر Flutter حتى يكمل تنفيذ جميع المراحل.

ملف APK الناتج:

```text
build\app\outputs\flutter-apk\app-release.apk
```

## التوقيع قبل النشر

إصدار `v2.0.0` المنشور موقّع بمفتاح إصدار خاص بالمشروع (ليس مفتاح debug)، والتوقيع يُتحقق منه في خط البناء. مفتاح الإصدار محفوظ كسرّ في المستودع، ولو ضاع لا يمكن نشر تحديث بنفس الهوية، فاحتفظ بنسخة منه. لو أردت نشر التطبيق على Google Play فاتبع دليل Flutter الرسمي: <https://docs.flutter.dev/deployment/android#sign-the-app>.

## الاختبارات

`flutter test` يشغّل 86 اختبارًا (و8 اختبارات لقطات شاشة تُتخطّى ما لم تُطلب):

- `question_generation_test.dart`: مستوى كل مولّد، المدى العددي المسجّل لكل
  مولّد، نافذة المستويات في السحب العشوائي، ترتيب جلسة الدرس، الزعيم، التحدي
  اليومي، سباق الدقيقة، وإعادة بناء الأسئلة من معرّفاتها.
- `answer_checker_test.dart`: فحص الإجابة لكل نوع من الأنواع الخمسة، بما فيها
  الأرقام العربية، الكسور غير المختصرة، والإجابات الناقصة.
- `rewards_test.dart`: النجوم والخبرة والجواهر، أول إتمام، إعادة الدرس،
  السلسلة، الزعماء، الشارات، والرقم القياسي.
- `persistence_test.dart`: الحفظ والاستعادة، وترحيل قوائم محفوظة بطول مختلف،
  والقيم التالفة، وإعادة الضبط.
- `widget/screens_test.dart`: شاشة الخريطة وشرح الدرس وجلسة تدريب كاملة على
  مقاس هاتف (360×640) ومقاس لوح (800×1280).
- `maths_verification_test.dart`: تحقق حسابي مستقل من الأسئلة المولَّدة
  (التفاصيل في القسم التالي).
- `screenshots/screens_test.dart`: لقطات الشاشة؛ تُتخطّى في التشغيل العادي
  وتُولَّد بأمر `NUQTA_SCREENSHOTS=1`.

## الاختبارات من سطر الأوامر

```bash
flutter pub get
flutter test
flutter analyze
```

## Technical decisions

- **Flutter and Dart.** One codebase for Android and Windows, and the framework handles Arabic right-to-left layout without a second stylesheet.
- **Every answer decided in one `AnswerChecker`.** The five question types used to check themselves in their own places, which drifted; one class keeps the rule in one spot.
- **Question generation behind a `QuestionSource` seam**, so tests can drive it with a fixed seed and get the same questions twice.
- **Progress in `shared_preferences` as plain JSON.** No account, no server and no network, which is what makes offline a property of the build rather than a promise.
- **No `INTERNET` permission in the release manifest**, so the offline claim can be checked rather than believed.

## Problems hit and how they were fixed

- Saved progress was being lost, and the level formula disagreed with itself between screens. Both were fixed in one change that put the formula in one place.
- A bad saved state crashed the screen it was read on. It now shows a message and carries on.
- The map node animation was built on first use, which stuttered. It is now built in `initState`.
- The release build needed the Kotlin Gradle plugin applied in the app module before it would assemble.

## حدود معروفة

- الفصل الدراسي الأول فقط: 16 درسًا من أربع وحدات، ولا يحتوي التطبيق محتوى الفصل الثاني.
- لا حساب ولا مزامنة. التقدم محفوظ على الجهاز وحده، وضياع الجهاز يعني ضياع التقدم.
- المحتوى الرياضي لم يُراجع من معلم مادة، والتحقق الآلي يغطي جزءًا من الأسئلة لا كلها (انظر «التحقق من صحة الرياضيات»).
- الواجهة عربية فقط، دون لغة ثانية.
- أسئلة الكتاب المدخلة 80 سؤالًا مختارة للتدريب، وليست كل تدريبات الكتاب.

## بنية الكود

```mermaid
flowchart TD
    main[main.dart] --> app[NuqtaApp]
    app --> shell[GameShell: خريطة، تحديات، ملف، مكافآت]
    shell --> screens[الشاشات: الخريطة، شرح الدرس، جلسة اللعب، النتيجة]
    screens --> src[QuestionSource]
    src --> bank[BankQuestionSource → QuestionBank]
    bank --> gens[gen_unit1 / gen_unit23 / gen_unit4: 132 مولّدًا]
    bank --> fixed[fixed_content + curriculum: 192 سؤالًا ثابتًا]
    screens --> checker[AnswerChecker]
    checker --> model[model.dart: Fr، parseNumber، normalizeDigits]
    screens --> game[GameStore: مكافآت وسلاسل وشارات]
    game --> progress[ProgressStore: خبرة ونجوم]
    game --> prefs[PrefsStore]
    progress --> prefs
    prefs --> sp[(shared_preferences على الجهاز)]
    data[curriculum.dart: 4 وحدات، 16 درسًا] --> bank
    data --> screens
```

طبقات: `lib/data/` (المنهج والتخزين)، `lib/game/core/` (النطاق: الأسئلة،
الحكم على الإجابة، المكافآت، الجلسات)، `lib/game/ui/` (العرض فقط)،
`lib/utils/` (اتجاه النص). الشاشات لا تولّد أسئلة ولا تقارن إجابات ولا تلمس
`SharedPreferences` مباشرة.

## التحقق من صحة الرياضيات

لا يمكن التحقق يدويًا من 132 مولّدًا، فالطريقة المتبعة:

1. **فحص بنيوي لكل مولّد:** 132 مولّدًا × 150 بذرة = 19,800 سؤالًا. يتحقق من:
   نص غير فارغ، لا `null`/`NaN`، أربعة خيارات مختلفة، فهرس إجابة صالح، عدم
   وجود خيار خاطئ يساوي الإجابة الصحيحة عدديًا، قبول الإجابة المعلنة في
   الأسئلة الكتابية، وإعادة بناء السؤال من معرّفه. النتيجة: **0 إخفاق**.
2. **إعادة حساب مستقلة:** محرّك حساب مكتوب في الاختبار (`test/maths_verification_test.dart`)
   يحل التعبير من نص السؤال بكسر نسبي دقيق ويقارن بالإجابة المعلنة:
   - تعبيرات حسابية (جمع وطرح وضرب وقسمة وأقواس وكسور): **1,200 سؤال**.
   - تعويض في مقدار جبري عند قيمة معطاة: **240 سؤالًا**.
   - حل معادلة خطية بالتعويض في الطرفين: **480 سؤالًا**.
   - تناسب بالضرب التبادلي: **51 سؤالًا** (الباقي بصيغ لم يفهمها المحرّك).
   - الإجمالي: **1,971 سؤالًا** أُعيد حسابها، **0 إخفاق**.
3. **ما لم يُتحقق منه:** الأسئلة الهندسية (الزوايا والأشكال والمضلعات
   والإحداثيات)، وأسئلة الإحصاء والقراءة من التمثيلات، وأسئلة المجموعات،
   وصح/خطأ التي تحتاج فهمًا لغويًا — كلها مرّت الفحص البنيوي فقط، ولم تُتحقق
   رياضيًا آليًا. هذه تحتاج مراجعة معلم مادة قبل الاعتماد الأكاديمي.

## الترخيص

MIT — انظر [LICENSE](LICENSE).

## ملفات مفيدة

- `docs/CONTENT_COVERAGE.md`: خريطة تغطية دروس الكتاب.
- `docs/CONTENT_AND_LEVELS.md`: مصدر المحتوى، تعريف مستويات الصعوبة، ومراجعة العربية وRTL.
- `docs/GAME_SYSTEMS.md`: العوالم، أنواع الأسئلة وفحصها، المكافآت، حفظ التقدم.
- `docs/GAME_DESIGN.md`: تصميم اللعبة بالتفصيل.

## التواصل

فارس منجي · [fmongy9@gmail.com](mailto:fmongy9@gmail.com) · [LinkedIn](https://www.linkedin.com/in/fares-mongy-1ba705391)
