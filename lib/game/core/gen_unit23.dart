import 'model.dart';

String _t(int v) => v >= 0 ? '+ $v' : '- ${-v}';

// ════════════════════════ 2-1 التعبيرات والصيغ ════════════════════════
List<Gen> lessonExpressions() => [
      // تعويض في مقدار
      Gen(1, (r) {
        final a = r.between(2, 9);
        final b = r.nonZero(-9, 9);
        final s = r.nonZero(-4, 7);
        return inputQ('أوجد قيمة المقدار  ${lin(a, b)}  عندما س = $s', '${a * s + b}',
            hint: 'ضع قيمة س مكان الحرف ثم احسب.',
            expl: 'نعوّض: $a × ${sg(s)} ${_t(b)} = ${a * s} ${_t(b)} = ${a * s + b}.');
      }),
      // محيط المستطيل
      Gen(1, (r) {
        final l = r.between(4, 20);
        final w = r.between(2, l - 1);
        return inputQ('محيط المستطيل = 2 × (الطول + العرض). ما محيط مستطيل طوله $l سم وعرضه $w سم؟', '${2 * (l + w)}',
            unit: 'سم',
            hint: 'اجمع الطول والعرض أولًا ثم اضرب في 2.',
            expl: '2 × ($l + $w) = 2 × ${l + w} = ${2 * (l + w)} سم.');
      }),
      // ترجمة لفظ إلى مقدار
      Gen(1, (r) {
        const names = {2: 'ضعف', 3: 'ثلاثة أمثال', 4: 'أربعة أمثال', 5: 'خمسة أمثال'};
        final k = r.between(2, 5);
        var c = r.between(1, 9);
        if (c == k) c++;
        final plus = r.chance();
        final b = plus ? c : -c;
        final text = '${names[k]} العدد س ${plus ? 'مضافًا إليه' : 'مطروحًا منه'} $c';
        return choiceQ(r, 'أي مقدار جبري يعبّر عن: $text ؟', lin(k, b), [lin(k, -b), lin(c, k), '${k + c}س', lin(1, k + b)],
            hint: 'ابدأ بالجزء الذي يتضمن الحرف س، ثم أضف أو اطرح العدد.',
            expl: '${names[k]} س هو ${k}س، ثم ${plus ? 'نضيف' : 'نطرح'} $c فنحصل على ${lin(k, b)}.');
      }),
      // قانون التحويل
      Gen(2, (r) {
        const table = {41: 5, 50: 10, 59: 15, 68: 20, 77: 25, 86: 30, 95: 35, 104: 40, 212: 100};
        final f = r.pick(table.keys.toList());
        final c = table[f]!;
        return inputQ('تُحسب درجة الحرارة بالسلزيوس من الفهرنهايت بالقانون: C = 5/9 × (F - 32). أوجد C عندما F = $f', '$c',
            unit: '°',
            hint: 'اطرح 32 أولًا، ثم اضرب في 5/9.',
            expl: 'C = 5/9 × ($f - 32) = 5/9 × ${f - 32} = $c.',
            level: 2);
      }),
      // معامل / عدد الحدود
      Gen(1, (r) {
        if (r.chance()) {
          final a = r.nonZero(-9, 9);
          final v = r.pick(['س', 'ص']);
          return choiceQ(r, 'ما معامل $v في الحد  ${a}$v ؟', '$a', numWrongs(r, a),
              hint: 'المعامل هو العدد المضروب في المتغير.',
              expl: 'الحد ${a}$v معامله $a.');
        }
        final withY = r.chance();
        final a = r.between(2, 9);
        final b = r.between(2, 9);
        final c = r.between(1, 9);
        final expr = withY ? '${a}س + ${b}ص - $c' : '${a}س + $c';
        final count = withY ? 3 : 2;
        return choiceQ(r, 'كم حدًّا في المقدار الجبري  $expr ؟', '$count', ['1', '2', '3', '4', '5'],
            hint: 'الحدود تُفصل بينها علامتا + و -.',
            expl: 'المقدار $expr يتكوّن من $count حدود.');
      }),
      // تبسيط حدود متشابهة
      Gen(2, (r) {
        final a = r.between(1, 7);
        final c = r.between(1, 7);
        final b = r.nonZero(-6, 9);
        var d = r.nonZero(-6, 9);
        if (b + d == 0) d = d == 9 ? 8 : d + 1;
        if (d == 0 || b + d == 0) d = b.abs() + 1;
        final expr = '${coef(a)}س ${_t(b)} + ${coef(c)}س ${_t(d)}';
        return choiceQ(r, 'بسّط المقدار:  $expr', lin(a + c, b + d), [lin(a + c, b - d), lin(a * c, b + d), '${a + c + b + d}س', lin(a + c + 1, b + d)],
            hint: 'اجمع الحدود المتشابهة معًا: حدود س مع حدود س، والأعداد مع الأعداد.',
            expl: 'حدود س: ${coef(a)}س + ${coef(c)}س = ${coef(a + c)}س، والأعداد: ${sg(b)} + ${sg(d)} = ${b + d}، فالناتج ${lin(a + c, b + d)}.',
            level: 2);
      }),
      // مساحة المثلث
      Gen(2, (r) {
        final b = r.between(3, 14);
        final h = 2 * r.between(2, 6);
        return inputQ('مساحة المثلث = 1/2 × القاعدة × الارتفاع. ما مساحة مثلث قاعدته $b سم وارتفاعه $h سم؟', '${b * h ~/ 2}',
            unit: 'سم²',
            hint: 'اضرب القاعدة في الارتفاع ثم خذ النصف.',
            expl: '1/2 × $b × $h = ${b * h ~/ 2} سم².',
            level: 2);
      }),
      // تعبير أم معادلة
      Gen(1, (r) {
        final a = r.between(2, 9);
        final b = r.between(1, 9);
        final eq = r.chance();
        final claimEq = r.chance();
        final text = eq ? '${lin(a, b)} = ${a * 3 + b}' : lin(a, b);
        return tfQ('الجملة  $text  ${claimEq ? 'معادلة' : 'تعبير جبري وليست معادلة'}.', claimEq == eq,
            hint: 'المعادلة فيها علامة مساواة تربط بين طرفين.',
            expl: eq ? 'فيها علامة مساواة، فهي معادلة.' : 'لا توجد فيها علامة مساواة، فهي تعبير جبري.');
      }),
      // مقدار بمتغيرين
      Gen(2, (r) {
        final a = r.between(2, 6);
        final b = r.between(2, 6);
        final s = r.between(1, 6);
        final t = r.between(1, 6);
        return inputQ('أوجد قيمة المقدار  ${a}س + ${b}ص  عندما س = $s وص = $t', '${a * s + b * t}',
            hint: 'عوّض عن كل حرف بقيمته.',
            expl: '$a × $s + $b × $t = ${a * s} + ${b * t} = ${a * s + b * t}.',
            level: 2);
      }),
    ];

// ════════════════════════ 2-2 المعادلات الخطية ════════════════════════
List<Gen> lessonEquations() => [
      // س ± a = b
      Gen(1, (r) {
        final x = r.between(1, 20);
        final a = r.between(1, 15);
        final plus = r.chance();
        final c = plus ? x + a : x - a;
        return inputQ('أوجد قيمة س:  س ${plus ? '+' : '-'} $a = $c', '$x',
            hint: plus ? 'اطرح $a من الطرفين.' : 'أضف $a إلى الطرفين.',
            expl: plus ? 'س = $c - $a = $x.' : 'س = $c + $a = $x.');
      }),
      // a س = b
      Gen(1, (r) {
        final a = r.between(2, 9);
        final x = r.nonZero(-9, 12);
        return inputQ('أوجد قيمة س:  ${a}س = ${a * x}', '$x',
            hint: 'اقسم الطرفين على معامل س.',
            expl: 'س = ${a * x} ÷ $a = $x.');
      }),
      // a س + b = c
      Gen(2, (r) {
        final a = r.between(2, 9);
        final b = r.nonZero(-15, 15);
        final x = r.nonZero(-8, 12);
        final c = a * x + b;
        return inputQ('حلّ المعادلة:  ${lin(a, b)} = $c', '$x',
            hint: 'تخلّص من الحد الثابت أولًا، ثم اقسم على المعامل.',
            expl: '${a}س = $c ${b > 0 ? '-' : '+'} ${b.abs()} = ${c - b}، ثم س = ${c - b} ÷ $a = $x.',
            level: 2);
      }),
      // س ÷ a + b = c
      Gen(3, (r) {
        final a = r.between(2, 6);
        final k = r.nonZero(-6, 8);
        final b = r.nonZero(-9, 9);
        final c = k + b;
        return inputQ('حلّ المعادلة:  س ÷ $a ${_t(b)} = $c', '${a * k}',
            hint: 'أزل الحد الثابت أولًا، ثم اضرب الطرفين في $a.',
            expl: 'س ÷ $a = $c ${b > 0 ? '-' : '+'} ${b.abs()} = $k، ثم س = $k × $a = ${a * k}.',
            level: 3);
      }),
      // أي قيمة حل
      Gen(1, (r) {
        final a = r.between(2, 6);
        final b = r.nonZero(-9, 9);
        final x = r.between(1, 9);
        final c = a * x + b;
        return choiceQ(r, 'أي القيم التالية حلّ للمعادلة  ${lin(a, b)} = $c ؟', '$x', numWrongs(r, x, allowNegative: false),
            hint: 'جرّب التعويض في المعادلة.',
            expl: 'عند س = $x: $a × $x ${_t(b)} = $c، والطرفان متساويان.');
      }),
      // مسألة التاكسي
      Gen(2, (r) {
        final f = r.pick([3, 4, 5, 6, 8, 10]);
        final k = r.pick([2, 3, 4, 5, 6]);
        final x = r.between(3, 20);
        final total = f + k * x;
        return inputQ('أجرة تاكسي: $f جنيهات عند فتح العداد، ثم $k جنيهات لكل كيلومتر. دفع راكب $total جنيهًا. كم كيلومترًا قطع؟', '$x',
            unit: 'كم',
            hint: 'اكتب المعادلة: $f + $k × س = $total.',
            expl: '$k × س = $total - $f = ${total - f}، إذن س = ${total - f} ÷ $k = $x.',
            level: 2);
      }),
      // لغز عدد
      Gen(2, (r) {
        final a = r.between(2, 6);
        final b = r.between(1, 9);
        final x = r.between(2, 12);
        final plus = r.chance();
        final c = plus ? a * x + b : a * x - b;
        return inputQ('عدد إذا ضربناه في $a ثم ${plus ? 'أضفنا' : 'طرحنا'} $b كان الناتج $c. ما هذا العدد؟', '$x',
            hint: 'سمِّ العدد س واكتب المعادلة: ${lin(a, plus ? b : -b)} = $c.',
            expl: '${a}س = ${plus ? c - b : c + b}، ثم س = $x.',
            level: 2);
      }),
      // أول خطوة
      Gen(2, (r) {
        final a = r.between(2, 9);
        final b = r.nonZero(-12, 12);
        final x = r.between(2, 9);
        final c = a * x + b;
        final first = b > 0 ? 'نطرح $b من الطرفين' : 'نضيف ${-b} إلى الطرفين';
        return choiceQ(r, 'ما الخطوة الأولى المناسبة لحل المعادلة  ${lin(a, b)} = $c ؟', first,
            ['نقسم الطرفين على $a', 'نضرب الطرفين في $a', 'نجمع $a و${b.abs()} معًا', 'نطرح $a من الطرفين'],
            hint: 'نبدأ بالتخلص من العملية الأبعد عن المتغير.',
            expl: 'نبدأ بالتخلص من الحد الثابت: $first، ثم نقسم على $a.',
            level: 2);
      }),
      // محيط مستطيل
      Gen(3, (r) {
        final l = r.between(6, 20);
        final w = r.between(3, l - 1);
        return inputQ('مستطيل محيطه ${2 * (l + w)} سم وعرضه $w سم. ما طوله؟', '$l',
            unit: 'سم',
            hint: 'المحيط = 2 × (الطول + العرض) فاكتب معادلة بالمجهول ل.',
            expl: '2 × (ل + $w) = ${2 * (l + w)} ⇒ ل + $w = ${l + w} ⇒ ل = $l.',
            level: 3);
      }),
      // صح/خطأ: التحقق من حل
      Gen(1, (r) {
        final a = r.between(2, 6);
        final b = r.nonZero(-9, 9);
        final x = r.between(1, 9);
        final c = a * x + b;
        final ok = r.chance();
        final v = ok ? x : x + r.pick([-1, 1, 2]);
        return tfQ('س = $v هو حلّ المعادلة  ${lin(a, b)} = $c .', ok,
            hint: 'عوّض بقيمة س وانظر هل يتساوى الطرفان.',
            expl: ok ? 'التعويض يعطي $c = $c، فالقيمة حلّ.' : 'التعويض يعطي ${a * v + b} وليس $c، فالقيمة ليست حلًّا.');
      }),
    ];

// ════════════════════════ 3-1 تنظيم البيانات ════════════════════════
List<Gen> lessonData() => [
      // تكرار قيمة
      Gen(1, (r) {
        final vals = List.generate(r.between(9, 12), (_) => r.between(1, 5));
        final v = r.pick(vals);
        final cnt = vals.where((e) => e == v).length;
        return inputQ('البيانات:  ${vals.join('، ')}  كم مرة تكرر العدد $v ؟', '$cnt',
            hint: 'عُدّ ظهور العدد $v بين البيانات.',
            expl: 'ظهر العدد $v ما مجموعه $cnt مرات.');
      }),
      // مجموع التكرارات
      Gen(1, (r) {
        final f = List.generate(4, (_) => r.between(2, 12));
        final s = f.reduce((a, b) => a + b);
        return inputQ('جدول تكراري تكراراته:  ${f.join('، ')}  كم عدد البيانات الكلي؟', '$s',
            hint: 'عدد البيانات يساوي مجموع التكرارات.',
            expl: '${f.join(' + ')} = $s.');
      }),
      // تكرار ناقص
      Gen(2, (r) {
        final f = List.generate(3, (_) => r.between(3, 12));
        final miss = r.between(2, 12);
        final total = f.reduce((a, b) => a + b) + miss;
        return inputQ('في جدول تكراري عدد البيانات $total، وتكرارات ثلاث فئات منه  ${f.join('، ')}  فما تكرار الفئة الرابعة؟', '$miss',
            hint: 'اطرح مجموع التكرارات المعروفة من العدد الكلي.',
            expl: '$total - (${f.join(' + ')}) = $miss.',
            level: 2);
      }),
      // النسبة المئوية للتكرار
      Gen(2, (r) {
        final tot = r.pick([20, 25, 40, 50]);
        var f = r.between(2, tot ~/ 2);
        while ((f * 100) % tot != 0) {
          f = r.between(2, tot ~/ 2);
        }
        return inputQ('في عينة من $tot طالبًا اختار $f منهم الكرة. ما النسبة المئوية لهؤلاء؟', '${f * 100 ~/ tot}',
            unit: '%',
            hint: 'النسبة المئوية = التكرار ÷ المجموع × 100.',
            expl: '$f ÷ $tot × 100 = ${f * 100 ~/ tot}%.',
            level: 2);
      }),
      // ساق وأوراق
      Gen(2, (r) {
        final stem = r.between(1, 9);
        final leaves = r.sample(List.generate(10, (i) => i), 3)..sort();
        final big = r.chance();
        final ans = stem * 10 + (big ? leaves.last : leaves.first);
        return inputQ('في مخطط الساق والأوراق، الصف  $stem | ${leaves.join(' ')}  يعني القيم ${leaves.map((l) => stem * 10 + l).join('، ')}. ما ${big ? 'أكبر' : 'أصغر'} قيمة في هذا الصف؟', '$ans',
            hint: 'اجمع رقم الساق مع الورقة لتحصل على القيمة.',
            expl: 'القيم هي ${leaves.map((l) => stem * 10 + l).join('، ')}، و${big ? 'أكبرها' : 'أصغرها'} $ans.',
            level: 2);
      }),
      // جدول فئات: أقل من
      Gen(2, (r) {
        final f = List.generate(4, (_) => r.between(2, 10));
        final lessThan = r.chance();
        final ans = lessThan ? f[0] + f[1] + f[2] : f[2] + f[3];
        final table = '(0 – 9) تكرارها ${f[0]}، (10 – 19) تكرارها ${f[1]}، (20 – 29) تكرارها ${f[2]}، (30 – 39) تكرارها ${f[3]}';
        return inputQ('جدول تكراري لدرجات الطلاب: $table. كم طالبًا ${lessThan ? 'درجته أقل من 30' : 'درجته 20 أو أكثر'}؟', '$ans',
            hint: lessThan ? 'اجمع تكرارات الفئات التي قبل 30.' : 'اجمع تكرارات الفئات من 20 فما فوق.',
            expl: lessThan ? '${f[0]} + ${f[1]} + ${f[2]} = $ans.' : '${f[2]} + ${f[3]} = $ans.',
            level: 2);
      }),
      // أنسب تمثيل
      Gen(1, (r) {
        const cases = [
          ['مقارنة مبيعات أربعة أنواع من الفاكهة', 'مخطط الأعمدة'],
          ['عرض نسبة كل بند من مصروف الأسرة إلى المجموع', 'القطاعات الدائرية'],
          ['عرض تكرارات درجات 40 طالبًا في فئات متساوية', 'المدرج التكراري'],
          ['عرض القيم الأصلية للبيانات مرتبة في صفوف بحسب خانة العشرات', 'الساق والأوراق'],
        ];
        final c = r.pick(cases);
        return choiceQ(r, 'ما أنسب تمثيل لـ: ${c[0]} ؟', c[1], cases.where((e) => e[1] != c[1]).map((e) => e[1]),
            hint: 'فكّر: هل نقارن كميات؟ أم نعرض أجزاء من الكل؟ أم نوزع بيانات على فئات؟',
            expl: 'أنسب تمثيل هنا هو ${c[1]}.');
      }),
    ];

// ════════════════════════ 3-2 الوسط الحسابي ════════════════════════
List<Gen> lessonMean() => [
      // الوسط لقيم
      Gen(1, (r) {
        while (true) {
          final cnt = r.between(3, 6);
          final m = r.between(4, 20);
          final dev = List.generate(cnt - 1, (_) => r.between(-5, 5));
          final last = -dev.reduce((a, b) => a + b);
          dev.add(last);
          final vals = dev.map((d) => m + d).toList();
          if (vals.any((v) => v <= 0) || last.abs() > 9) continue;
          final shuffled = r.shuffled(vals);
          final sum = vals.reduce((a, b) => a + b);
          return inputQ('أوجد الوسط الحسابي للقيم:  ${shuffled.join('، ')}', '$m',
              hint: 'اجمع القيم ثم اقسم على عددها.',
              expl: 'المجموع = ${shuffled.join(' + ')} = $sum، وعدد القيم $cnt، فالوسط = $sum ÷ $cnt = $m.');
        }
      }),
      // قيمة ناقصة
      Gen(2, (r) {
        while (true) {
          final cnt = r.between(4, 6);
          final m = r.between(8, 20);
          final known = List.generate(cnt - 1, (_) => m + r.between(-6, 6));
          final miss = cnt * m - known.reduce((a, b) => a + b);
          if (miss < 1 || miss > 2 * m + 10) continue;
          return inputQ('الوسط الحسابي لـ $cnt قيم يساوي $m. إذا كانت ${cnt - 1} منها:  ${known.join('، ')}  فما القيمة المتبقية؟', '$miss',
              hint: 'مجموع القيم كلها = الوسط × العدد.',
              expl: 'المجموع الكلي = $m × $cnt = ${m * cnt}، ومجموع المعروفة ${known.reduce((a, b) => a + b)}، فالمتبقية = $miss.',
              level: 2);
        }
      }),
      // وسيط فردي
      Gen(2, (r) {
        final vals = r.sample(List.generate(30, (i) => i + 1), r.pick([5, 7]));
        final sorted = [...vals]..sort();
        final med = sorted[sorted.length ~/ 2];
        return inputQ('أوجد الوسيط للقيم:  ${vals.join('، ')}', '$med',
            hint: 'رتّب القيم أولًا ثم اختر القيمة التي في المنتصف.',
            expl: 'بعد الترتيب: ${sorted.join('، ')}، والقيمة الوسطى هي $med.',
            level: 2);
      }),
      // وسيط زوجي
      Gen(3, (r) {
        final vals = r.sample(List.generate(30, (i) => i + 1), r.pick([4, 6]));
        final sorted = [...vals]..sort();
        final a = sorted[sorted.length ~/ 2 - 1];
        final b = sorted[sorted.length ~/ 2];
        return inputQ('أوجد الوسيط للقيم:  ${vals.join('، ')}', n((a + b) / 2),
            hint: 'مع العدد الزوجي من القيم نأخذ وسط القيمتين الأوسطين بعد الترتيب.',
            expl: 'بعد الترتيب: ${sorted.join('، ')}؛ القيمتان الوسطيان $a و$b، ووسطهما ($a + $b) ÷ 2 = ${n((a + b) / 2)}.',
            level: 3);
      }),
      // المنوال
      Gen(1, (r) {
        final mode = r.between(1, 9);
        final rest = r.sample(List.generate(9, (i) => i + 1).where((v) => v != mode).toList(), r.between(3, 5));
        final vals = r.shuffled([mode, mode, mode, ...rest, rest.first]);
        return inputQ('أوجد المنوال للقيم:  ${vals.join('، ')}', '$mode',
            hint: 'المنوال هو القيمة الأكثر تكرارًا.',
            expl: 'العدد $mode تكرر 3 مرات وهو الأكثر تكرارًا، فهو المنوال.');
      }),
      // وسط جديد بعد إضافة قيمة
      Gen(3, (r) {
        final cnt = r.between(4, 6);
        final m = r.between(8, 20);
        final d = r.between(1, 3);
        final x = m + (cnt + 1) * d;
        return inputQ('الوسط الحسابي لـ $cnt قيم هو $m. بعد إضافة قيمة جديدة أصبح الوسط ${m + d}. ما القيمة المضافة؟', '$x',
            hint: 'قارن المجموع قبل الإضافة وبعدها.',
            expl: 'المجموع الجديد = ${m + d} × ${cnt + 1} = ${(m + d) * (cnt + 1)}، والقديم = $m × $cnt = ${m * cnt}، والفرق هو القيمة المضافة = $x.',
            level: 3);
      }),
      // وسط جدول تكراري
      Gen(3, (r) {
        for (var i = 0; i < 300; i++) {
          final vals = r.sample(List.generate(9, (k) => k + 1), 3)..sort();
          final f = List.generate(3, (_) => r.between(1, 6));
          final total = f.reduce((a, b) => a + b);
          final sum = List.generate(3, (k) => vals[k] * f[k]).reduce((a, b) => a + b);
          if (sum % total != 0) continue;
          final table = List.generate(3, (k) => 'القيمة ${vals[k]} تكرارها ${f[k]}').join('، ');
          return inputQ('جدول تكراري:  $table. ما الوسط الحسابي؟', '${sum ~/ total}',
              hint: 'اضرب كل قيمة في تكرارها واجمع، ثم اقسم على مجموع التكرارات.',
              expl: 'المجموع = ${List.generate(3, (k) => '${vals[k]}×${f[k]}').join(' + ')} = $sum، ومجموع التكرارات $total، فالوسط = ${sum ~/ total}.',
              level: 3);
        }
        return inputQ('جدول تكراري: القيمة 2 تكرارها 2، القيمة 4 تكرارها 2. ما الوسط الحسابي؟', '3',
            hint: 'اضرب كل قيمة في تكرارها.', expl: '(2×2 + 4×2) ÷ 4 = 3.', level: 3);
      }),
      // مجموع من الوسط
      Gen(1, (r) {
        final m = r.between(5, 20);
        final cnt = r.between(3, 8);
        return inputQ('الوسط الحسابي لـ $cnt قيم يساوي $m. ما مجموع هذه القيم؟', '${m * cnt}',
            hint: 'المجموع = الوسط × عدد القيم.',
            expl: '$m × $cnt = ${m * cnt}.');
      }),
    ];

// ════════════════════════ 3-3 القطاعات الدائرية ════════════════════════
List<Gen> lessonPie() => [
      // كسر → زاوية
      Gen(1, (r) {
        final tot = r.pick([20, 24, 30, 36, 40, 45, 60, 72, 90]);
        final f = r.between(1, tot ~/ 2);
        final ang = f * 360 ~/ tot;
        return inputQ('في مخطط دائري لبيانات عددها $tot، يمثل أحد القطاعات $f منها. ما زاوية هذا القطاع؟', '$ang',
            unit: '°',
            hint: 'الزاوية = التكرار ÷ المجموع × 360.',
            expl: '$f ÷ $tot × 360 = $ang°.');
      }),
      // نسبة → زاوية
      Gen(1, (r) {
        final p = r.pick([5, 10, 15, 20, 25, 30, 40, 50, 60, 75]);
        return inputQ('قطاع في مخطط دائري يمثل $p% من البيانات. ما زاويته؟', '${p * 360 ~/ 100}',
            unit: '°',
            hint: 'الزاوية = النسبة × 360.',
            expl: '$p ÷ 100 × 360 = ${p * 360 ~/ 100}°.');
      }),
      // زاوية → نسبة
      Gen(2, (r) {
        final ang = 18 * r.between(1, 15);
        return inputQ('قطاع زاويته $ang° في مخطط دائري. ما النسبة المئوية التي يمثلها؟', '${ang * 100 ~/ 360}',
            unit: '%',
            hint: 'النسبة = الزاوية ÷ 360 × 100.',
            expl: '$ang ÷ 360 × 100 = ${ang * 100 ~/ 360}%.',
            level: 2);
      }),
      // زاوية → عدد
      Gen(2, (r) {
        final tot = r.pick([20, 24, 30, 36, 40, 45, 60, 72, 90, 120, 180]);
        final k = r.between(2, tot ~/ 3);
        final ang = k * 360 ~/ tot;
        return inputQ('رُسم مخطط دائري لبيانات $tot طالبًا، وكانت زاوية قطاع الرياضة $ang°. كم طالبًا يمثل هذا القطاع؟', '$k',
            hint: 'عدد الطلاب = الزاوية ÷ 360 × $tot.',
            expl: '$ang ÷ 360 × $tot = $k طالبًا.',
            level: 2);
      }),
      // زاوية ناقصة
      Gen(2, (r) {
        final a = 10 * r.between(3, 9);
        final b = 10 * r.between(3, 9);
        final c = 10 * r.between(3, 9);
        final d = 360 - a - b - c;
        return inputQ('في مخطط دائري أربعة قطاعات، زوايا ثلاثة منها $a° و$b° و$c°. ما زاوية القطاع الرابع؟', '$d',
            unit: '°',
            hint: 'مجموع زوايا القطاعات كلها 360°.',
            expl: '360 - ($a + $b + $c) = $d°.',
            level: 2);
      }),
      // الكل من الجزء
      Gen(3, (r) {
        final tot = r.pick([20, 24, 30, 36, 40, 45, 60, 72, 90, 120]);
        final k = r.between(2, tot ~/ 3);
        final ang = k * 360 ~/ tot;
        return inputQ('قطاع زاويته $ang° في مخطط دائري يمثل $k طالبًا. كم عدد كل الطلاب في المخطط؟', '$tot',
            hint: 'الكل = عدد الطلاب في القطاع × 360 ÷ زاويته.',
            expl: '$k × 360 ÷ $ang = $tot طالبًا.',
            level: 3);
      }),
      // صح/خطأ نسبة وزاوية
      Gen(2, (r) {
        final p = r.pick([10, 20, 25, 30, 40, 50]);
        final ok = r.chance();
        final ang = ok ? p * 360 ~/ 100 : p * 360 ~/ 100 + r.pick([-20, -10, 10, 20]);
        return tfQ('قطاع زاويته $ang° يمثل $p% من البيانات.', ok,
            hint: 'احسب الزاوية الصحيحة التي تمثل $p% وقارنها.',
            expl: 'الزاوية التي تمثل $p% هي ${p * 360 ~/ 100}°${ok ? '، وهي المعطاة.' : ' وليست $ang°.'}',
            level: 2);
      }),
    ];
