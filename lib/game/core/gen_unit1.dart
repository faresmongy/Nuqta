import 'model.dart';

int lcm(int a, int b) => a ~/ gcd(a, b) * b;

/// كسر حقيقي مختصر بمقام من القائمة.
Fr properFr(Rng r, {List<int> dens = const [2, 3, 4, 5, 6, 8, 10, 12]}) {
  while (true) {
    final d = r.pick(dens);
    final nn = r.between(1, d - 1);
    if (gcd(nn, d) == 1) return Fr(nn, d);
  }
}

// ════════════════════════ 1-1 التناسب ════════════════════════
List<Gen> lessonProportion() => [
      // حل تناسب بإخفاء أحد الحدود
      Gen(1, (r) {
        final a = r.between(2, 9);
        var b = r.between(2, 9);
        if (b == a) b = a == 9 ? 8 : a + 1;
        final m = r.between(2, 9);
        final vals = [a, b, a * m, b * m];
        final h = r.between(0, 3);
        String t(int i) => i == h ? 'س' : '${vals[i]}';
        final ans = vals[h];
        return inputQ('أوجد قيمة س في التناسب:  ${t(0)}/${t(1)} = ${t(2)}/${t(3)}', '$ans',
            hint: 'استخدم الضرب التبادلي: حاصل ضرب الطرفين = حاصل ضرب الوسطين.',
            expl: 'الضرب التبادلي: ${t(0)} × ${t(3)} = ${t(1)} × ${t(2)}، ومنه س = $ans.');
      }),
      // نسبة مكافئة
      Gen(1, (r) {
        final a = r.between(1, 7);
        var b = r.between(2, 9);
        while (gcd(a, b) != 1 || a == b) {
          b = r.between(2, 9);
        }
        final k = r.between(2, 6);
        return choiceQ(r, 'أي نسبة تكافئ النسبة $a : $b ؟', '${a * k} : ${b * k}',
            ['${a + k} : ${b + k}', '${a * k} : $b', '$a : ${b * k}', '${a * k} : ${b + k}', '${a + k} : ${b * k}'],
            hint: 'اضرب حدّي النسبة في العدد نفسه.',
            expl: '$a × $k = ${a * k} و $b × $k = ${b * k}، فنحصل على نسبة تكافئ الأصلية.');
      }),
      // أبسط صورة
      Gen(1, (r) {
        final g = r.between(2, 9);
        final p = r.between(1, 8);
        var q = r.between(2, 9);
        while (gcd(p, q) != 1 || p == q) {
          q = r.between(2, 9);
        }
        return choiceQ(r, 'اكتب النسبة ${g * p} : ${g * q} في أبسط صورة.', '$p : $q',
            ['${g * p} : $q', '$p : ${g * q}', '${p + 1} : $q', '$q : $p', '$p : ${q + 1}'],
            hint: 'اقسم الحدّين على العامل المشترك الأكبر.',
            expl: 'نقسم الحدّين على $g فنحصل على $p : $q، ولا يوجد عامل مشترك آخر.');
      }),
      // صح/خطأ: هل هي تناسب؟
      Gen(2, (r) {
        final a = r.between(2, 8);
        var b = r.between(3, 9);
        if (b == a) b++;
        final k = r.between(2, 5);
        final truth = r.chance();
        final c = a * k;
        final d = truth ? b * k : b * k + r.pick([-1, 1, 2]);
        return tfQ('النسبتان $a/$b و $c/$d تكوّنان تناسبًا.', truth,
            hint: 'قارن حاصلَي الضرب التبادلي.',
            expl: truth
                ? 'الضرب التبادلي: $a × $d = ${a * d} و $b × $c = ${b * c} وهما متساويان، إذن هما تناسب.'
                : 'الضرب التبادلي: $a × $d = ${a * d} بينما $b × $c = ${b * c} وهما مختلفان، إذن ليسا تناسبًا.');
      }),
      // إيجاد الحد المجهول في نسبة
      Gen(2, (r) {
        final p = r.between(2, 7);
        var q = r.between(3, 9);
        if (q == p) q++;
        final k = r.between(2, 9);
        return inputQ('إذا كانت النسبة أ : ب = $p : $q وكانت أ = ${p * k}، فما قيمة ب؟', '${q * k}',
            hint: 'كم مرة ضُرب الحدّ $p ليصبح ${p * k}؟ اضرب الحدّ $q في العدد نفسه.',
            expl: 'ضُرب الحدّ الأول في $k، فنضرب الثاني في $k أيضًا: $q × $k = ${q * k}.',
            level: 2);
      }),
      // جدول تناسبي؟
      Gen(3, (r) {
        final k = r.between(2, 9);
        final truth = r.chance();
        final xs = r.pick([
          [1, 2, 3],
          [2, 4, 6],
          [1, 3, 5],
          [2, 3, 5],
        ]);
        final ys = xs.map((x) => x * k).toList();
        if (!truth) ys[r.between(1, 2)] += r.pick([-1, 1, 2]);
        final pairs = List.generate(3, (i) => '(${xs[i]}، ${ys[i]})').join(' و ');
        return tfQ('الأزواج $pairs تمثل علاقة تناسبية بين س وص.', truth,
            hint: 'احسب ص ÷ س لكل زوج: هل الناتج ثابت؟',
            expl: truth
                ? 'ص ÷ س = $k في كل الأزواج، فالنسبة ثابتة والعلاقة تناسبية.'
                : 'قيمة ص ÷ س ليست ثابتة في كل الأزواج، إذن العلاقة ليست تناسبية.',
            level: 3);
      }),
      // ثابت التناسب
      Gen(3, (r) {
        final x0 = r.between(2, 8);
        final k = r.between(2, 9);
        var z = r.between(3, 12);
        if (z == x0) z++;
        return inputQ('ص تتناسب طرديًا مع س، وكانت ص = ${k * x0} عندما س = $x0. فما قيمة ص عندما س = $z؟', '${k * z}',
            hint: 'أوجد أولًا قيمة ص ÷ س (ثابت التناسب).',
            expl: 'ثابت التناسب = ${k * x0} ÷ $x0 = $k، إذن ص = $k × $z = ${k * z}.',
            level: 3);
      }),
    ];

// ════════════════════════ 1-2 تطبيقات النسبة والتناسب ════════════════════════
List<Gen> lessonApplications() => [
      // مقياس خريطة → مسافة حقيقية بالكم
      Gen(1, (r) {
        final nn = r.pick([100000, 200000, 500000]);
        final a = r.between(2, 12);
        final km = a * nn ~/ 100000;
        return inputQ('مقياس رسم خريطة 1 : $nn. إذا كانت المسافة بين مدينتين على الخريطة $a سم، فكم كيلومترًا المسافة الحقيقية؟', '$km',
            unit: 'كم',
            hint: 'اضرب في المقياس ثم حوّل من السنتيمتر إلى الكيلومتر (الكيلومتر = 100000 سم).',
            expl: 'الطول الحقيقي = $a × $nn = ${a * nn} سم = $km كم.');
      }),
      // رسم → مبنى بالمتر
      Gen(2, (r) {
        final nn = r.pick([50, 100, 200, 500]);
        var a = r.between(2, 20);
        if (nn == 50 && a.isOdd) a++;
        final m = a * nn ~/ 100;
        return inputQ('في رسم مقياسه 1 : $nn، طول مبنى $a سم. كم مترًا الطول الحقيقي للمبنى؟', '$m',
            unit: 'م',
            hint: 'الطول الحقيقي = طول الرسم × $nn (بالسنتيمتر) ثم حوّل إلى متر.',
            expl: '$a × $nn = ${a * nn} سم = $m م.',
            level: 2);
      }),
      // حقيقي → رسم
      Gen(2, (r) {
        final nn = r.pick([50, 100, 200, 500]);
        var a = r.between(2, 20);
        if (nn == 50 && a.isOdd) a++;
        final m = a * nn ~/ 100;
        return inputQ('ارتفاع شجرة حقيقي $m متر. كم سنتيمترًا يكون ارتفاعها في رسم مقياسه 1 : $nn؟', '$a',
            unit: 'سم',
            hint: 'حوّل المتر إلى سنتيمتر أولًا ثم اقسم على $nn.',
            expl: '$m م = ${m * 100} سم، ثم ${m * 100} ÷ $nn = $a سم.',
            level: 2);
      }),
      // سعر الوحدة
      Gen(1, (r) {
        final nn = r.between(3, 9);
        final unitPrice = r.between(2, 15);
        final m = nn * r.between(2, 6);
        return inputQ('ثمن $nn من الأقلام ${nn * unitPrice} جنيهًا. فما ثمن $m من الأقلام نفسها؟', '${m * unitPrice}',
            unit: 'جنيه',
            hint: 'أوجد ثمن القلم الواحد أولًا.',
            expl: 'ثمن القلم = ${nn * unitPrice} ÷ $nn = $unitPrice، إذن ثمن $m = $m × $unitPrice = ${m * unitPrice} جنيهًا.');
      }),
      // سرعة ثابتة
      Gen(1, (r) {
        final v = r.between(40, 90);
        final h = r.between(2, 5);
        final h2 = h + r.between(1, 4);
        return inputQ('تقطع سيارة ${v * h} كم خلال $h من الساعات بسرعة ثابتة. كم كيلومترًا تقطع خلال $h2 من الساعات بالسرعة نفسها؟', '${v * h2}',
            unit: 'كم',
            hint: 'أوجد المسافة في ساعة واحدة.',
            expl: 'السرعة = ${v * h} ÷ $h = $v كم/ساعة، فالمسافة = $v × $h2 = ${v * h2} كم.');
      }),
      // تقسيم تناسبي
      Gen(2, (r) {
        final p = r.between(1, 7);
        var q = r.between(1, 7);
        if (q == p) q = p == 7 ? 6 : p + 1;
        final k = r.between(5, 30);
        final total = k * (p + q);
        return inputQ('قُسّم مبلغ $total جنيهًا بين أحمد وسارة بنسبة $p : $q. كم جنيهًا يأخذ أحمد؟', '${k * p}',
            unit: 'جنيه',
            hint: 'اجمع أجزاء النسبة، ثم أوجد قيمة الجزء الواحد.',
            expl: 'مجموع الأجزاء = ${p + q}، قيمة الجزء = $total ÷ ${p + q} = $k، نصيب أحمد = $p × $k = ${k * p} جنيهًا.',
            level: 2);
      }),
      // خصم
      Gen(2, (r) {
        final price = 20 * r.between(2, 20);
        final p = r.pick([10, 20, 25, 50]);
        final off = price * p ~/ 100;
        return inputQ('ثمن سلعة $price جنيهًا، وخُفّض ثمنها $p%. فما ثمنها بعد الخفض؟', '${price - off}',
            unit: 'جنيه',
            hint: 'احسب قيمة الخصم ($p% من $price) ثم اطرحها من الثمن.',
            expl: 'الخصم = $price × $p ÷ 100 = $off جنيهًا، والثمن بعد الخفض = $price - $off = ${price - off} جنيهًا.',
            level: 2);
      }),
      // تكبير صورة
      Gen(2, (r) {
        final w = r.between(3, 9);
        final h = r.between(4, 12);
        final k = r.between(2, 5);
        return inputQ('صورة بُعداها $w سم و$h سم، كُبّرت بحيث أصبح عرضها ${w * k} سم مع الحفاظ على الشكل. ما طولها الجديد؟', '${h * k}',
            unit: 'سم',
            hint: 'كم مرة كبّرنا العرض؟ كبّر الطول بالمعدل نفسه.',
            expl: 'معامل التكبير = ${w * k} ÷ $w = $k، فالطول الجديد = $h × $k = ${h * k} سم.',
            level: 2);
      }),
      // مقياس رسم: تكبير أم تصغير
      Gen(2, (r) {
        final sc = r.pick([
          [2, 1],
          [5, 1],
          [10, 1],
          [1, 2],
          [1, 10],
          [1, 50],
          [1, 100],
        ]);
        final enlarge = sc[0] > sc[1];
        final claim = r.chance();
        final truth = claim == enlarge;
        return tfQ('مقياس الرسم ${sc[0]} : ${sc[1]} يعني أن الرسم ${claim ? 'مُكبَّر' : 'مُصغَّر'} عن الحقيقة.', truth,
            hint: 'قارن حدّ الرسم (الأول) بالحدّ الحقيقي (الثاني).',
            expl: enlarge
                ? 'الحدّ الأول (${sc[0]}) أكبر من الثاني (${sc[1]})، فالرسم أكبر من الحقيقة، أي تكبير.'
                : 'الحدّ الأول (${sc[0]}) أصغر من الثاني (${sc[1]})، فالرسم أصغر من الحقيقة، أي تصغير.',
            level: 2);
      }),
      // وصفة
      Gen(2, (r) {
        final per = r.between(1, 3);
        final persons = r.between(2, 5);
        final m = persons * r.between(2, 5);
        return inputQ('وصفة تكفي $persons أشخاص وتحتاج ${per * persons} أكواب أرز. كم كوبًا نحتاج لـ $m شخصًا؟', '${per * m}',
            unit: 'كوب',
            hint: 'أوجد ما يحتاجه الشخص الواحد.',
            expl: 'الشخص الواحد يحتاج $per كوبًا، إذن $m شخصًا يحتاجون $per × $m = ${per * m} كوبًا.');
      }),
    ];

// ════════════════════════ 1-3 المجموعات ════════════════════════
({List<int> a, List<int> b}) _twoSets(Rng r) {
  while (true) {
    final all = r.shuffled(List.generate(9, (i) => i + 1));
    final common = all.take(r.between(1, 2)).toList();
    final rest = all.skip(common.length).toList();
    final onlyA = rest.take(r.between(1, 3)).toList();
    final onlyB = rest.skip(onlyA.length).take(r.between(1, 3)).toList();
    if (onlyA.isEmpty || onlyB.isEmpty) continue;
    return (a: [...common, ...onlyA]..sort(), b: [...common, ...onlyB]..sort());
  }
}

List<Gen> lessonSets() => [
      // التقاطع
      Gen(1, (r) {
        final s = _twoSets(r);
        final inter = s.a.where(s.b.contains).toList();
        final uni = {...s.a, ...s.b}.toList();
        final onlyA = s.a.where((x) => !s.b.contains(x)).toList();
        final onlyB = s.b.where((x) => !s.a.contains(x)).toList();
        return choiceQ(r, 'إذا كانت أ = ${setStr(s.a)} وب = ${setStr(s.b)}، فما أ ∩ ب ؟', setStr(inter),
            [setStr(uni), setStr(onlyA), setStr(onlyB), setStr([...inter, onlyA.first])],
            hint: 'التقاطع هو العناصر الموجودة في المجموعتين معًا.',
            expl: 'العناصر المشتركة بين أ وب هي ${setStr(inter)}.');
      }),
      // الاتحاد
      Gen(1, (r) {
        final s = _twoSets(r);
        final inter = s.a.where(s.b.contains).toList();
        final uni = {...s.a, ...s.b}.toList();
        final onlyA = s.a.where((x) => !s.b.contains(x)).toList();
        return choiceQ(r, 'إذا كانت أ = ${setStr(s.a)} وب = ${setStr(s.b)}، فما أ ∪ ب ؟', setStr(uni),
            [setStr(inter), setStr(s.a), setStr(s.b), setStr(uni.where((x) => x != onlyA.first))],
            hint: 'الاتحاد يجمع كل العناصر دون تكرار.',
            expl: 'نجمع عناصر المجموعتين ونكتب المكرر مرة واحدة: ${setStr(uni)}.');
      }),
      // عدد عناصر الاتحاد
      Gen(2, (r) {
        final a = r.between(6, 15);
        final b = r.between(6, 15);
        final c = r.between(1, (a < b ? a : b) - 2);
        return inputQ('عدد عناصر أ = $a، وعدد عناصر ب = $b، وعدد عناصر أ ∩ ب = $c. كم عدد عناصر أ ∪ ب ؟', '${a + b - c}',
            hint: 'العناصر المشتركة عُدّت مرتين، فاطرحها مرة.',
            expl: '$a + $b - $c = ${a + b - c}.',
            level: 2);
      }),
      // الانتماء
      Gen(1, (r) {
        final s = r.sample(List.generate(9, (i) => i + 1), r.between(3, 5))..sort();
        final inSet = r.chance();
        final x = inSet ? r.pick(s) : r.pick(List.generate(9, (i) => i + 1).where((v) => !s.contains(v)).toList());
        final useIn = r.chance();
        final truth = useIn ? inSet : !inSet;
        return tfQ('العبارة  $x ${useIn ? '∈' : '∉'} ${setStr(s)}  صحيحة.', truth,
            hint: 'هل العدد $x موجود بين عناصر المجموعة؟',
            expl: inSet ? 'العدد $x موجود في المجموعة، فهو ينتمي إليها (∈).' : 'العدد $x غير موجود في المجموعة، فهو لا ينتمي إليها (∉).');
      }),
      // مجموعة جزئية
      Gen(2, (r) {
        final s = r.sample(List.generate(9, (i) => i + 1), 4)..sort();
        final outside = List.generate(9, (i) => i + 1).where((v) => !s.contains(v)).toList();
        final sub = r.sample(s, r.between(2, 3));
        final bads = <String>{};
        for (var t = 0; t < 60 && bads.length < 3; t++) {
          bads.add(setStr([...r.sample(s, 2), r.pick(outside)]));
        }
        bads.add(setStr([...sub, r.pick(outside)]));
        bads.remove(setStr(sub));

        return choiceQ(r, 'أي المجموعات التالية مجموعة جزئية من أ = ${setStr(s)} ؟', setStr(sub), bads,
            hint: 'المجموعة الجزئية كل عناصرها موجودة في أ.',
            expl: 'كل عناصر ${setStr(sub)} موجودة في أ، بينما غيرها يحتوي عددًا ليس في أ.',
            level: 2);
      }),
      // كتابة بطريقة السرد
      Gen(2, (r) {
        final t = r.pick([
          ['الأعداد الزوجية الموجبة الأصغر من 10', [2, 4, 6, 8]],
          ['الأعداد الفردية الموجبة الأصغر من 10', [1, 3, 5, 7, 9]],
          ['مضاعفات العدد 3 الموجبة الأصغر من 16', [3, 6, 9, 12, 15]],
          ['مضاعفات العدد 4 الموجبة الأصغر من 21', [4, 8, 12, 16, 20]],
          ['عوامل العدد 12', [1, 2, 3, 4, 6, 12]],
          ['عوامل العدد 18', [1, 2, 3, 6, 9, 18]],
          ['عوامل العدد 20', [1, 2, 4, 5, 10, 20]],
          ['الأعداد الأولية الأصغر من 12', [2, 3, 5, 7, 11]],
          ['الأعداد الصحيحة الموجبة الأصغر من 6', [1, 2, 3, 4, 5]],
        ]);
        final els = (t[1] as List).cast<int>();
        final mx = els.last;
        return choiceQ(r, 'اكتب بطريقة السرد المجموعة: ${t[0]}.', setStr(els),
            [setStr(els.skip(1)), setStr(els.take(els.length - 1)), setStr([...els, mx + 1]), setStr([0, ...els])],
            hint: 'اكتب العناصر واحدًا واحدًا ثم راجع الشرط.',
            expl: 'العناصر التي تحقق الشرط هي ${setStr(els)}.',
            level: 2);
      }),
      // مسألة فن
      Gen(3, (r) {
        final total = r.between(30, 40);
        final x = r.between(8, 16);
        final y = r.between(8, 16);
        final z = r.between(3, 7);
        final none = total - (x + y - z);
        return inputQ('في فصل $total طالبًا: $x يحبون كرة القدم، و$y يحبون السباحة، و$z يحبون الاثنين معًا. كم طالبًا لا يحب أيًّا منهما؟', '$none',
            hint: 'أوجد عدد من يحبون واحدة على الأقل (الاتحاد) ثم اطرحه من $total.',
            expl: 'من يحبون واحدة على الأقل = $x + $y - $z = ${x + y - z}، والباقون = $total - ${x + y - z} = $none.',
            level: 3);
      }),
    ];

// ════════════════════════ 1-4 الأعداد الصحيحة ════════════════════════
List<Gen> lessonIntegers() => [
      // جمع وطرح
      Gen(1, (r) {
        final a = r.nonZero(-15, 15);
        final b = r.nonZero(-15, 15);
        final add = r.chance();
        final ans = add ? a + b : a - b;
        return inputQ('احسب:  ${sg(a)} ${add ? '+' : '-'} ${sg(b)}', '$ans',
            hint: add ? 'تحرّك على خط الأعداد: يمينًا للموجب ويسارًا للسالب.' : 'الطرح هو جمع النظير الجمعي: أ - ب = أ + (-ب).',
            expl: add ? '${sg(a)} + ${sg(b)} = $ans.' : '${sg(a)} - ${sg(b)} = ${sg(a)} + ${sg(-b)} = $ans.');
      }),
      // ضرب
      Gen(1, (r) {
        final a = r.nonZero(-9, 9);
        final b = r.nonZero(-9, 9);
        final same = (a < 0) == (b < 0);
        return inputQ('احسب:  ${sg(a)} × ${sg(b)}', '${a * b}',
            hint: 'إشارتان متشابهتان تعطيان ناتجًا موجبًا، ومختلفتان تعطيان سالبًا.',
            expl: '${a.abs()} × ${b.abs()} = ${a.abs() * b.abs()}، والإشارتان ${same ? 'متشابهتان فالناتج موجب' : 'مختلفتان فالناتج سالب'}: ${a * b}.');
      }),
      // قسمة
      Gen(2, (r) {
        final b = r.nonZero(-9, 9);
        final q = r.nonZero(-12, 12);
        return inputQ('احسب:  ${sg(b * q)} ÷ ${sg(b)}', '$q',
            hint: 'اقسم القيمتين المطلقتين ثم حدّد الإشارة بالقاعدة نفسها.',
            expl: '${(b * q).abs()} ÷ ${b.abs()} = ${q.abs()}، والإشارتان ${q > 0 ? 'متشابهتان فالناتج موجب' : 'مختلفتان فالناتج سالب'}: $q.',
            level: 2);
      }),
      // ضرب عدة أعداد
      Gen(2, (r) {
        final f = [r.nonZero(-5, 5), r.nonZero(-5, 5), r.nonZero(-5, 5)];
        final neg = f.where((v) => v < 0).length;
        return inputQ('احسب:  ${sg(f[0])} × ${sg(f[1])} × ${sg(f[2])}', '${f[0] * f[1] * f[2]}',
            hint: 'عدّ الأعداد السالبة: عدد زوجي منها يعطي ناتجًا موجبًا.',
            expl: 'يوجد $neg عدد سالب، فالناتج ${neg.isEven ? 'موجب' : 'سالب'}: ${f[0] * f[1] * f[2]}.',
            level: 2);
      }),
      // ترتيب تصاعدي
      Gen(2, (r) {
        final v = r.sample(List.generate(19, (i) => i - 9), 4);
        final asc = [...v]..sort();
        String j(List<int> l) => l.join(' < ');
        final desc = asc.reversed.toList();
        final swapMid = [asc[0], asc[2], asc[1], asc[3]];
        final swapEnds = [asc[3], asc[1], asc[2], asc[0]];
        return choiceQ(r, 'أي ترتيب تصاعدي (من الأصغر إلى الأكبر) صحيح للأعداد: ${v.join('، ')} ؟', j(asc), [j(desc), j(swapMid), j(swapEnds)],
            hint: 'على خط الأعداد، كلما اتجهنا يسارًا صغر العدد.',
            expl: 'الأصغر هو الأبعد يسارًا على خط الأعداد، فالترتيب: ${j(asc)}.',
            level: 2);
      }),
      // درجة الحرارة
      Gen(1, (r) {
        final t = r.between(-5, 15);
        final d = r.between(3, 15);
        return inputQ('كانت درجة الحرارة $t درجة صباحًا، ثم انخفضت $d درجة. ما درجة الحرارة الآن؟', '${t - d}',
            unit: 'درجة',
            hint: 'الانخفاض يعني طرح.',
            expl: '$t - $d = ${t - d}.');
      }),
      // الغواص
      Gen(2, (r) {
        final a = r.between(4, 20);
        final b = r.between(2, a + 6);
        return inputQ('غواص على عمق $a مترًا تحت سطح البحر (أي عند -$a)، ثم صعد $b مترًا. ما العدد الذي يعبّر عن موقعه الآن؟', '${-a + b}',
            hint: 'الصعود يعني الجمع: -$a + $b.',
            expl: '-$a + $b = ${-a + b}.',
            level: 2);
      }),
      // صح/خطأ قاعدة الإشارات
      Gen(1, (r) {
        final a = r.nonZero(-9, 9);
        final b = r.nonZero(-9, 9);
        final positive = a * b > 0;
        final claimPositive = r.chance();
        return tfQ('ناتج ${sg(a)} × ${sg(b)} عدد ${claimPositive ? 'موجب' : 'سالب'}.', claimPositive == positive,
            hint: 'قارن إشارتَي العددين.',
            expl: '${sg(a)} × ${sg(b)} = ${a * b}، وهو عدد ${positive ? 'موجب' : 'سالب'}.');
      }),
      // النظير الجمعي
      Gen(1, (r) {
        final x = r.nonZero(-20, 20);
        return choiceQ(r, 'ما النظير الجمعي للعدد ${sg(x)} ؟', '${-x}', ['$x', '${x + 1}', '${-x + 1}', '0'],
            hint: 'النظير الجمعي هو العدد الذي مجموعه مع العدد الأصلي صفر.',
            expl: '${sg(x)} + ${sg(-x)} = 0، إذن النظير الجمعي هو ${-x}.');
      }),
      // ترتيب العمليات
      Gen(2, (r) {
        final a = r.nonZero(-10, 10);
        final b = r.between(2, 6);
        final c = r.between(2, 6);
        return inputQ('احسب:  ${sg(a)} + $b × (-$c)', '${a + b * -c}',
            hint: 'الضرب يسبق الجمع.',
            expl: 'نضرب أولًا: $b × (-$c) = ${-b * c}، ثم نجمع: ${sg(a)} + ${sg(-b * c)} = ${a + b * -c}.',
            level: 2);
      }),
    ];

// ════════════════════════ 1-5 الأعداد النسبية ════════════════════════
List<Gen> lessonRationals() => [
      // جمع كسور
      Gen(1, (r) {
        final f1 = properFr(r);
        var f2 = properFr(r);
        while (f2 == f1) {
          f2 = properFr(r);
        }
        final l = lcm(f1.d, f2.d);
        final s = f1 + f2;
        return inputQ('احسب بأبسط صورة:  ${f1.n}/${f1.d} + ${f2.n}/${f2.d}', s.toString(),
            hint: 'وحّد المقامين أولًا (المضاعف المشترك الأصغر $l).',
            expl: 'نوحّد المقامين: ${f1.n * l ~/ f1.d}/$l + ${f2.n * l ~/ f2.d}/$l = ${f1.n * l ~/ f1.d + f2.n * l ~/ f2.d}/$l = $s.');
      }),
      // طرح كسور
      Gen(2, (r) {
        var f1 = properFr(r);
        var f2 = properFr(r);
        while (f1 == f2) {
          f2 = properFr(r);
        }
        if (f1.compareTo(f2) < 0) {
          final t = f1;
          f1 = f2;
          f2 = t;
        }
        final l = lcm(f1.d, f2.d);
        final s = f1 - f2;
        return inputQ('احسب بأبسط صورة:  ${f1.n}/${f1.d} - ${f2.n}/${f2.d}', s.toString(),
            hint: 'وحّد المقامين ثم اطرح البسطين.',
            expl: '${f1.n * l ~/ f1.d}/$l - ${f2.n * l ~/ f2.d}/$l = ${f1.n * l ~/ f1.d - f2.n * l ~/ f2.d}/$l = $s.',
            level: 2);
      }),
      // ضرب
      Gen(2, (r) {
        final f1 = properFr(r);
        final f2 = properFr(r);
        final p = f1 * f2;
        return inputQ('احسب بأبسط صورة:  ${f1.n}/${f1.d} × ${f2.n}/${f2.d}', p.toString(),
            hint: 'اضرب البسطين معًا والمقامين معًا ثم بسّط.',
            expl: '(${f1.n} × ${f2.n}) / (${f1.d} × ${f2.d}) = ${f1.n * f2.n}/${f1.d * f2.d} = $p.',
            level: 2);
      }),
      // قسمة
      Gen(3, (r) {
        final f1 = properFr(r);
        final f2 = properFr(r);
        final q = f1 / f2;
        return inputQ('احسب بأبسط صورة:  ${f1.n}/${f1.d} ÷ ${f2.n}/${f2.d}', q.toString(),
            hint: 'القسمة تتحول إلى ضرب في مقلوب المقسوم عليه.',
            expl: '${f1.n}/${f1.d} × ${f2.d}/${f2.n} = ${f1.n * f2.d}/${f1.d * f2.n} = $q.',
            level: 3);
      }),
      // الأكبر
      Gen(1, (r) {
        final fs = <Fr>[];
        while (fs.length < 4) {
          final f = properFr(r);
          if (!fs.contains(f)) fs.add(f);
        }
        final best = fs.reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
        return choiceQ(r, 'أي الكسور التالية هو الأكبر؟', best.toString(), fs.where((f) => f != best).map((f) => f.toString()),
            hint: 'حوّل الكسور إلى مقام مشترك، أو إلى أعداد عشرية للمقارنة.',
            expl: 'بتحويل الكسور إلى أعداد عشرية نجد أن الأكبر هو $best، وقيمته تقريبًا ${n(double.parse(best.value.toStringAsFixed(2)))}.');
      }),
      // عشري → كسر
      Gen(2, (r) {
        const table = <List<String>>[
          ['0.5', '1/2'],
          ['0.25', '1/4'],
          ['0.75', '3/4'],
          ['0.2', '1/5'],
          ['0.4', '2/5'],
          ['0.6', '3/5'],
          ['0.8', '4/5'],
          ['0.125', '1/8'],
          ['0.35', '7/20'],
          ['0.15', '3/20'],
          ['1.5', '3/2'],
          ['2.5', '5/2'],
        ];
        final t = r.pick(table);
        final others = table.where((e) => e[1] != t[1]).map((e) => e[1]).toList();
        return choiceQ(r, 'اكتب العدد العشري ${t[0]} على صورة كسر في أبسط صورة.', t[1], others,
            hint: 'اكتب العدد على مقام 10 أو 100 أو 1000 ثم بسّط.',
            expl: '${t[0]} يساوي ${t[1]} بعد التبسيط.',
            level: 2);
      }),
      // كسر من كمية
      Gen(1, (r) {
        final f = properFr(r, dens: const [2, 3, 4, 5, 6, 8, 10]);
        final k = r.between(2, 9);
        final total = f.d * k;
        return inputQ('ما قيمة ${f.n}/${f.d} من العدد $total ؟', '${f.n * k}',
            hint: 'اقسم $total على ${f.d} ثم اضرب في ${f.n}.',
            expl: '$total ÷ ${f.d} = $k، ثم $k × ${f.n} = ${f.n * k}.');
      }),
      // صح/خطأ: عدد نسبي
      Gen(1, (r) {
        final v = r.between(1, 9);
        final kind = r.between(0, 2);
        if (kind == 0) {
          return tfQ('الكسر $v/0 عدد نسبي.', false,
              hint: 'ما شرط المقام في العدد النسبي؟',
              expl: 'المقام في العدد النسبي لا يمكن أن يساوي صفرًا، فالقسمة على صفر غير معرّفة.');
        }
        if (kind == 1) {
          final d = r.between(2, 9);
          return tfQ('العدد $v/$d عدد نسبي.', true,
              hint: 'العدد النسبي هو كسر بسطه ومقامه عددان صحيحان والمقام لا يساوي صفرًا.',
              expl: 'بسطه ومقامه عددان صحيحان والمقام لا يساوي صفرًا، فهو عدد نسبي.');
        }
        return tfQ('العدد الصحيح -$v عدد نسبي.', true,
            hint: 'هل يمكن كتابته على صورة كسر؟',
            expl: '-$v = -$v/1، فهو يكتب على صورة كسر بسطه ومقامه عددان صحيحان، إذن هو عدد نسبي.');
      }),
      // ترتيب العمليات مع الكسور
      Gen(3, (r) {
        final f1 = properFr(r);
        final f2 = properFr(r, dens: const [2, 3, 4, 5]);
        final f3 = properFr(r, dens: const [2, 3, 4, 5]);
        final prod = f2 * f3;
        final ans = f1 + prod;
        return inputQ('احسب بأبسط صورة:  ${f1.n}/${f1.d} + ${f2.n}/${f2.d} × ${f3.n}/${f3.d}', ans.toString(),
            hint: 'الضرب يسبق الجمع.',
            expl: 'نضرب أولًا: ${f2.n}/${f2.d} × ${f3.n}/${f3.d} = $prod، ثم نجمع: ${f1.n}/${f1.d} + $prod = $ans.',
            level: 3);
      }),
    ];
