import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/bidi.dart';

const Color petrol = Color(0xFF073F42);
const Color petrolLight = Color(0xFF0D6662);
const Color orange = Color(0xFFFF873E);
const Color aqua = Color(0xFF48C5B5);
const Color ink = Color(0xFF163B3B);

class MathVisualLab extends StatefulWidget {
  final String type;
  const MathVisualLab({super.key, required this.type});

  @override
  State<MathVisualLab> createState() => _MathVisualLabState();
}

class _MathVisualLabState extends State<MathVisualLab> {
  int scale = 2;
  int position = 3;
  int numerator = 3;
  int xValue = 4;
  int percent = 70;
  int angle = 55;
  int firstAngle = 55;
  int sides = 6;
  int vennMode = 0;
  int barFirst = 2;
  int parallelAngle = 65;
  bool showParallelogram = true;
  double pointX = 2;
  double pointY = 3;

  String _m(String text) => bidiMath(text);

  @override
  void initState() {
    super.initState();
    // الميزان يبدأ غير متزن ليكتشف الطالب القيمة بنفسه.
    if (widget.type == 'balance') xValue = 1;
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = switch (widget.type) {
      'angles' || 'parallel' || 'triangle' || 'quadrilateral' || 'polygon' || 'coordinates' => const Color(0xFF2388A0),
      'bars' || 'mean' || 'pie' => const Color(0xFF2F9A70),
      'algebra' || 'balance' => orange,
      _ => aqua,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0B4B4B),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: themeColor.withValues(alpha: .55)),
        boxShadow: [BoxShadow(color: themeColor.withValues(alpha: .12), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(color: orange.withValues(alpha: .16), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.touch_app_rounded, color: orange)),
            const SizedBox(width: 10),
            const Expanded(child: Text('مختبر الرياضيات التفاعلي', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900))),
            const Text('جرّب بنفسك', style: TextStyle(color: aqua, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 16),
          _buildVisual(themeColor),
        ],
      ),
    );
  }

  Widget _buildVisual(Color accent) {
    switch (widget.type) {
      case 'proportion':
        return Column(children: [
          Text(_m('النسبة 2 : 3 تكافئ ${2 * scale} : ${3 * scale}'), style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _ratioBar('2', 2, aqua),
          const SizedBox(height: 8),
          _ratioBar('3', 3, orange),
          const SizedBox(height: 14),
          _slider('معامل التكبير', scale.toDouble(), 1, 5, (v) => setState(() => scale = v.round()), divisions: 4),
          Text(_m('عندما نضرب طرفي النسبة في العدد نفسه تظل النسبة مكافئة.'), style: TextStyle(color: Colors.white70, height: 1.6)),
        ]);
      case 'scale':
        return Column(children: [
          Text(_m('مقياس الرسم 1 : 100'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 18),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: _scaleBlock('في الرسم', 72, aqua)),
            const SizedBox(width: 12),
            Expanded(child: _scaleBlock('في الحقيقة', (120 + scale * 22).toDouble(), orange)),
          ]),
          const SizedBox(height: 12),
          _slider('طول الرسم بالسنتيمتر', scale.toDouble(), 1, 5, (v) => setState(() => scale = v.round()), divisions: 4),
          Text(_m('طول الحقيقة = ${scale * 100} سم = ${scale} متر'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
        ]);
      case 'venn':
        return Column(children: [
          const SizedBox(height: 4),
          SizedBox(height: 184, child: CustomPaint(size: Size.infinite, painter: VennPainter(vennMode))),
          Row(children: [
            Expanded(child: _choicePill('التقاطع', vennMode == 0, () => setState(() => vennMode = 0))),
            const SizedBox(width: 8),
            Expanded(child: _choicePill('الاتحاد', vennMode == 1, () => setState(() => vennMode = 1))),
          ]),
          const SizedBox(height: 9),
          Text(_m(vennMode == 0 ? 'التقاطع يضيء الجزء المشترك بين المجموعتين فقط.' : 'الاتحاد يضم كل عناصر المجموعتين دون تكرار.'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.6)),
        ]);
      case 'integers':
        return Column(children: [
          Text(_m('موقع العدد على خط الأعداد: $position'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          SizedBox(height: 90, child: CustomPaint(size: Size.infinite, painter: NumberLinePainter(position))),
          _slider('حرّك المؤشر', position.toDouble(), -5, 5, (v) => setState(() => position = v.round()), divisions: 10),
          Text(_m(position < 0 ? 'عدد سالب: يقع يسار الصفر بمقدار ${position.abs()} وحدات.' : position > 0 ? 'عدد موجب: يقع يمين الصفر بمقدار $position وحدات.' : 'الصفر هو نقطة الفصل بين الأعداد الموجبة والسالبة.'), style: const TextStyle(color: Colors.white70, height: 1.6)),
        ]);
      case 'fractions':
        return Column(children: [
          Text(_m('الكسر الممثل: $numerator / 8'), style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          Row(children: List.generate(8, (i) => Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 250), height: 42, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: i < numerator ? orange : Colors.white12, borderRadius: BorderRadius.circular(7), border: Border.all(color: Colors.white24)))))),
          const SizedBox(height: 12),
          _slider('عدد الأجزاء الملوّنة', numerator.toDouble(), 1, 8, (v) => setState(() => numerator = v.round()), divisions: 7),
          Text(_m('المقام 8 يعني أن الشكل قُسّم إلى 8 أجزاء متساوية، والبسط $numerator يحدد الأجزاء المأخوذة.'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.6)),
        ]);
      case 'algebra':
        return Column(children: [
          Text(_m('إذا كانت س = $xValue'), style: const TextStyle(color: Colors.white70, fontSize: 15)),
          const SizedBox(height: 8),
          Text(_m('3س + 2 = ${3 * xValue} + 2 = ${3 * xValue + 2}'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          _slider('غيّر قيمة المتغير س', xValue.toDouble(), 1, 9, (v) => setState(() => xValue = v.round()), divisions: 8),
          Text(_m('تتغير قيمة المقدار عندما تتغير قيمة المتغير، بينما يبقى شكل التعبير نفسه.'), textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.6)),
        ]);
      case 'balance':
        final left = 2 * xValue + 1;
        return Column(children: [
          SizedBox(height: 150, child: CustomPaint(size: Size.infinite, painter: BalancePainter(left, 9))),
          Text(_m('2س + 1 = 9'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          _slider('جرّب قيمة س', xValue.toDouble(), 0, 8, (v) => setState(() => xValue = v.round()), divisions: 8),
          Text(_m(left == 9 ? 'اتزان! عند س = 4 يتساوى الطرفان.' : 'الطرف الأيسر = $left والطرف الأيمن = 9. ابحث عن القيمة التي تحقق التساوي.'), textAlign: TextAlign.center, style: TextStyle(color: left == 9 ? aqua : Colors.white70, fontWeight: FontWeight.w800, height: 1.6)),
        ]);
      case 'bars':
        return Column(children: [
          Text(_m('عدد الأهداف في أربع مباريات'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          SizedBox(height: 180, child: CustomPaint(size: Size.infinite, painter: BarChartPainter([barFirst, 4, 3, 6]))),
          _slider('غيّر أهداف المباراة الأولى', barFirst.toDouble(), 0, 10, (v) => setState(() => barFirst = v.round()), divisions: 10),
          Text(_m('غيّر العدد وشاهد العمود الأول يرتفع وينخفض. ارتفاع العمود يمثّل القيمة.'), textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
        ]);
      case 'mean':
        final mean = (xValue + 6 + 9) / 3;
        return Column(children: [
          Text(_m('القيم: $xValue ، 6 ، 9'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(_m('الوسط الحسابي = ${_trim(mean)}'), style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [for (final v in [xValue, 6, 9]) Expanded(child: Container(margin: const EdgeInsets.all(5), height: 62 + v * 7, alignment: Alignment.center, decoration: BoxDecoration(color: v == xValue ? orange : aqua, borderRadius: BorderRadius.circular(12)), child: Text(_m('$v'), style: const TextStyle(color: petrol, fontSize: 18, fontWeight: FontWeight.w900))))]),
          _slider('غيّر القيمة الأولى', xValue.toDouble(), 1, 9, (v) => setState(() => xValue = v.round()), divisions: 8),
          Text(_m('اجمع القيم الثلاث ثم اقسم المجموع على 3.'), style: TextStyle(color: Colors.white70)),
        ]);
      case 'pie':
        return Column(children: [
          Text(_m('المياه ${percent}%  •  اليابس ${100 - percent}%'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          SizedBox(height: 190, child: CustomPaint(size: Size.infinite, painter: PiePainter(percent / 100))),
          _slider('نسبة المياه', percent.toDouble(), 10, 90, (v) => setState(() => percent = v.round()), divisions: 80),
          Text(_m('زاوية قطاع المياه = ${((percent / 100) * 360).round()}°'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w800)),
        ]);
      case 'angles':
        return Column(children: [
          SizedBox(height: 190, child: CustomPaint(size: Size.infinite, painter: AnglePainter(angle.toDouble()))),
          Text(_m('قياس الزاوية: $angle° — ${_angleName(angle)}'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
          _slider('غيّر قياس الزاوية', angle.toDouble(), 0, 180, (v) => setState(() => angle = v.round()), divisions: 180),
        ]);
      case 'parallel':
        return Column(children: [
          SizedBox(height: 190, child: CustomPaint(size: Size.infinite, painter: ParallelPainter(parallelAngle))),
          _slider('غيّر ميل القاطع', parallelAngle.toDouble(), 40, 140, (v) => setState(() => parallelAngle = v.round()), divisions: 100),
          Text(_m('زاوية متناظرة = $parallelAngle°  •  زاوية داخلية على جهة واحدة = ${180 - parallelAngle}°'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, height: 1.5)),
          Text(_m('لاحظ كيف تتغيّر الزاوية، بينما تظل الزاويتان المتناظرتان متساويتين.'), textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
        ]);
      case 'triangle':
        final third = 180 - firstAngle - 60;
        return Column(children: [
          SizedBox(height: 180, child: CustomPaint(size: Size.infinite, painter: TrianglePainter(firstAngle.toDouble(), 60, third.toDouble()))),
          Text(_m('$firstAngle° + 60° + $third° = 180°'), style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
          _slider('غيّر الزاوية الأولى', firstAngle.toDouble(), 25, 95, (v) => setState(() => firstAngle = v.round()), divisions: 70),
          Text(_m('عندما تتغير زاويتان، تتغير الثالثة ليظل مجموع زوايا المثلث 180°.'), textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
        ]);
      case 'quadrilateral':
        return Column(children: [
          SizedBox(height: 190, child: CustomPaint(size: Size.infinite, painter: QuadrilateralPainter(showParallelogram))),
          Row(children: [
            Expanded(child: _choicePill('مستطيل', !showParallelogram, () => setState(() => showParallelogram = false))),
            const SizedBox(width: 8),
            Expanded(child: _choicePill('متوازي أضلاع', showParallelogram, () => setState(() => showParallelogram = true))),
          ]),
          const SizedBox(height: 9),
          Text(_m(showParallelogram ? 'متوازي الأضلاع: كل ضلعين متقابلين متوازيان ومتساويان.' : 'المستطيل: كل الزوايا الأربع قائمة، وكل ضلعين متقابلين متساويان.'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, height: 1.6)),
        ]);
      case 'polygon':
        return Column(children: [
          SizedBox(height: 190, child: CustomPaint(size: Size.infinite, painter: PolygonPainter(sides))),
          Text(_m('مضلع منتظم له $sides أضلاع'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
          _slider('عدد الأضلاع', sides.toDouble(), 3, 10, (v) => setState(() => sides = v.round()), divisions: 7),
          Text(_m('مجموع الزوايا الداخلية = ($sides - 2) × 180° = ${(sides - 2) * 180}°'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        ]);
      case 'coordinates':
        return Column(children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, 230);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: (d) => _movePoint(d.localPosition, size),
                onPanUpdate: (d) => _movePoint(d.localPosition, size),
                child: SizedBox(height: size.height, child: CustomPaint(size: Size.infinite, painter: CoordinatePainter(pointX, pointY))),
              );
            },
          ),
          Text(_m('النقطة الحالية: (${pointX.round()}، ${pointY.round()})'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          Text(_m('اسحب النقطة داخل المستوى الإحداثي لتغيير موقعها.'), style: TextStyle(color: Colors.white70)),
        ]);
      default:
        return Text(_m('استكشف الفكرة بالرسم والملاحظة.'), style: TextStyle(color: Colors.white70));
    }
  }

  void _movePoint(Offset p, Size size) {
    final unit = CoordinatePainter.unitFor(size);
    setState(() {
      pointX = ((p.dx - size.width / 2) / unit).roundToDouble().clamp(-5, 5).toDouble();
      pointY = ((size.height / 2 - p.dy) / unit).roundToDouble().clamp(-5, 5).toDouble();
    });
  }

  Widget _choicePill(String label, bool selected, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? orange.withValues(alpha: .2) : Colors.white.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: selected ? orange : Colors.white24),
          ),
          child: Center(child: Text(label, style: TextStyle(color: selected ? orange : Colors.white70, fontWeight: FontWeight.w900, fontSize: 12))),
        ),
      );

  Widget _ratioBar(String label, int amount, Color color) => Row(children: [
    SizedBox(width: 26, child: Text(label, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w900))),
    Expanded(child: Row(children: List.generate(amount * scale, (i) => Expanded(child: Container(height: 18, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5))))))),
    const SizedBox(width: 8), Text('${amount * scale}', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
  ]);

  Widget _scaleBlock(String label, double width, Color color) => Column(children: [
    Container(height: 42, width: width.clamp(30, 220).toDouble(), decoration: BoxDecoration(color: color.withValues(alpha: .22), border: Border.all(color: color, width: 2), borderRadius: BorderRadius.circular(8))),
    const SizedBox(height: 6), Text(label, style: const TextStyle(color: Colors.white70)),
  ]);

  Widget _slider(String label, double value, double min, double max, ValueChanged<double> onChanged, {int? divisions}) => Column(children: [
    Row(children: [Expanded(child: Text(label, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700))), Text(bidiMath(value.toStringAsFixed(0)), style: const TextStyle(color: orange, fontWeight: FontWeight.w900))]),
    Slider(value: value.clamp(min, max).toDouble(), min: min, max: max, divisions: divisions, activeColor: orange, inactiveColor: Colors.white24, onChanged: onChanged),
  ]);

  String _trim(double v) {
    final fixed = v.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _angleName(int value) {
    if (value == 0) return 'زاوية صفرية';
    if (value < 90) return 'حادة';
    if (value == 90) return 'قائمة';
    if (value < 180) return 'منفرجة';
    return 'مستقيمة';
  }
}

class VennPainter extends CustomPainter {
  final int mode; // 0: intersection, 1: union
  VennPainter(this.mode);

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width * .25, 77.0).toDouble();
    final c1 = Offset(size.width * .42, size.height * .48);
    final c2 = Offset(size.width * .62, size.height * .48);
    final p1 = Path()..addOval(Rect.fromCircle(center: c1, radius: r));
    final p2 = Path()..addOval(Rect.fromCircle(center: c2, radius: r));
    canvas.drawPath(p1, Paint()..color = aqua.withValues(alpha: mode == 1 ? .48 : .16));
    canvas.drawPath(p2, Paint()..color = orange.withValues(alpha: mode == 1 ? .48 : .16));
    if (mode == 0) {
      canvas.save();
      canvas.clipPath(p1);
      canvas.drawPath(p2, Paint()..color = const Color(0xFFFFD36A).withValues(alpha: .78));
      canvas.restore();
    }
    canvas.drawCircle(c1, r, Paint()..color = aqua..style = PaintingStyle.stroke..strokeWidth = 3);
    canvas.drawCircle(c2, r, Paint()..color = orange..style = PaintingStyle.stroke..strokeWidth = 3);
    _text(canvas, 'أ', Offset(c1.dx - 34, c1.dy - 5), aqua, 20);
    _text(canvas, 'ب', Offset(c2.dx + 17, c2.dy - 5), orange, 20);
    _text(canvas, 'مشترك', Offset(size.width * .5 - 23, c1.dy + r + 10), Colors.white70, 12);
    _text(canvas, '1، 2', Offset(c1.dx - 17, c1.dy + 2), Colors.white, 13);
    _text(canvas, '3', Offset(size.width * .5 - 5, c1.dy + 2), Colors.white, 13);
    _text(canvas, '4', Offset(c2.dx + 22, c2.dy + 2), Colors.white, 13);
  }

  @override
  bool shouldRepaint(covariant VennPainter oldDelegate) => oldDelegate.mode != mode;
}

class NumberLinePainter extends CustomPainter {
  final int value;
  NumberLinePainter(this.value);
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * .55; final left = 18.0; final right = size.width - 18; final step = (right-left)/10;
    final p = Paint()..color = Colors.white70..strokeWidth = 2;
    canvas.drawLine(Offset(left,y), Offset(right,y), p);
    for (var i=-5;i<=5;i++) {
      final x=left+(i+5)*step; canvas.drawLine(Offset(x,y-8),Offset(x,y+8),p);
      _text(canvas, '$i', Offset(x-4,y+13), i==0?orange:Colors.white70, 11);
    }
    final x=left+(value+5)*step;
    canvas.drawCircle(Offset(x,y), 10, Paint()..color=orange);
    canvas.drawLine(Offset(x,y-12), Offset(x,y-35), Paint()..color=orange..strokeWidth=3);
  }
  @override
  bool shouldRepaint(covariant NumberLinePainter oldDelegate) => oldDelegate.value != value;
}

class BalancePainter extends CustomPainter {
  final int left; final int right;
  BalancePainter(this.left,this.right);
  @override
  void paint(Canvas canvas, Size size) {
    final cx=size.width/2; final top=size.height*.35; final diff=(left-right).clamp(-8,8).toDouble()*.035;
    final beam=Paint()..color=orange..strokeWidth=8..strokeCap=StrokeCap.round;
    canvas.drawLine(Offset(cx-105,top+diff*80),Offset(cx+105,top-diff*80),beam);
    canvas.drawLine(Offset(cx,top-12),Offset(cx,top+45),Paint()..color=Colors.white70..strokeWidth=5);
    final base=Path()..moveTo(cx-35,top+45)..lineTo(cx+35,top+45)..lineTo(cx,top+85)..close();
    canvas.drawPath(base,Paint()..color=aqua);
    for(final side in [-1,1]) {
      final x=cx+side*82; final y=top+side*(-diff*80);
      canvas.drawLine(Offset(x,y),Offset(x-35,y+48),Paint()..color=Colors.white70..strokeWidth=2);
      canvas.drawLine(Offset(x,y),Offset(x+35,y+48),Paint()..color=Colors.white70..strokeWidth=2);
      canvas.drawLine(Offset(x-35,y+48),Offset(x+35,y+48),Paint()..color=(side < 0 ? aqua : orange)..strokeWidth=3);
      _text(canvas, side<0?'$left':'$right',Offset(x-8,y+15),Colors.white,16);
    }
    canvas.drawLine(Offset(cx-120,top+95),Offset(cx+120,top+95),Paint()..color=Colors.white38..strokeWidth=4);
  }
  @override
  bool shouldRepaint(covariant BalancePainter oldDelegate) => oldDelegate.left!=left || oldDelegate.right!=right;
}

class BarChartPainter extends CustomPainter {
  final List<int> values;
  BarChartPainter(this.values);
  @override
  void paint(Canvas canvas, Size size) {
    final bottom=size.height-22; final left=24.0; final max=values.reduce((a,b) => a > b ? a : b).toDouble();
    canvas.drawLine(Offset(left,bottom),Offset(size.width-5,bottom),Paint()..color=Colors.white54..strokeWidth=2);
    final gap=12.0; final bw=(size.width-left-20-gap*(values.length-1))/values.length;
    for(var i=0;i<values.length;i++) {
      final h=(bottom-18)*values[i]/max; final rect=Rect.fromLTWH(left+i*(bw+gap),bottom-h,bw,h);
      canvas.drawRRect(RRect.fromRectAndRadius(rect,const Radius.circular(7)),Paint()..color=i.isEven?aqua:orange);
      _text(canvas,'${values[i]}',Offset(rect.center.dx-5,rect.top-18),Colors.white,12);
      _text(canvas,'${i+1}',Offset(rect.center.dx-3,bottom+5),Colors.white70,11);
    }
  }
  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) => oldDelegate.values!=values;
}

class PiePainter extends CustomPainter {
  final double ratio;
  PiePainter(this.ratio);
  @override
  void paint(Canvas canvas, Size size) {
    final radius=math.min(size.width,size.height).toDouble()*.39; final center=Offset(size.width/2,size.height/2); final rect=Rect.fromCircle(center:center,radius:radius);
    canvas.drawArc(rect,-math.pi/2,math.pi*2*ratio,true,Paint()..color=aqua);
    canvas.drawArc(rect,-math.pi/2+math.pi*2*ratio,math.pi*2*(1-ratio),true,Paint()..color=orange);
    canvas.drawCircle(center,radius,Paint()..color=Colors.white.withValues(alpha:.75)..style=PaintingStyle.stroke..strokeWidth=2);
    _text(canvas,'${(ratio*100).round()}%',Offset(center.dx-radius*.35,center.dy-7),petrol,15);
    _text(canvas,'${((1-ratio)*100).round()}%',Offset(center.dx+radius*.27,center.dy-7),petrol,15);
  }
  @override
  bool shouldRepaint(covariant PiePainter oldDelegate) => oldDelegate.ratio!=ratio;
}

class AnglePainter extends CustomPainter {
  final double degrees;
  AnglePainter(this.degrees);
  @override
  void paint(Canvas canvas, Size size) {
    final center=Offset(size.width*.5,size.height*.82); final r=math.min(size.width*.36,size.height*.72).toDouble();
    final p=Paint()..color=Colors.white70..strokeWidth=4..strokeCap=StrokeCap.round;
    canvas.drawLine(center,Offset(center.dx+r,center.dy),p);
    final rad=degrees*math.pi/180;
    final end=Offset(center.dx+r*math.cos(rad),center.dy-r*math.sin(rad));
    canvas.drawLine(center,end,Paint()..color=orange..strokeWidth=5..strokeCap=StrokeCap.round);
    canvas.drawArc(Rect.fromCircle(center:center,radius:r*.38),-rad,rad,false,Paint()..color=aqua..style=PaintingStyle.stroke..strokeWidth=3);
    _text(canvas,'${degrees.round()}°',Offset(center.dx+10,center.dy-45),Colors.white,15);
    canvas.drawCircle(center,5,Paint()..color=orange);
  }
  @override
  bool shouldRepaint(covariant AnglePainter oldDelegate) => oldDelegate.degrees!=degrees;
}

class ParallelPainter extends CustomPainter {
  final int angle;
  ParallelPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final y1 = size.height * .28;
    final y2 = size.height * .72;
    final line = Paint()..color = aqua..strokeWidth = 4;
    canvas.drawLine(Offset(20, y1), Offset(size.width - 20, y1), line);
    canvas.drawLine(Offset(20, y2), Offset(size.width - 20, y2), line);
    final centerX = size.width * .5;
    final run = (size.height - 16) / math.tan(angle * math.pi / 180);
    final halfRun = (run / 2).clamp(-size.width * .38, size.width * .38).toDouble();
    final xTop = centerX - halfRun;
    final xBottom = centerX + halfRun;
    canvas.drawLine(Offset(xTop, 8), Offset(xBottom, size.height - 8), Paint()..color = orange..strokeWidth = 4);
    for (final y in [y1, y2]) {
      final x = xTop + (xBottom - xTop) * (y - 8) / (size.height - 16);
      canvas.drawCircle(Offset(x, y), 5, Paint()..color = Colors.white);
    }
    _text(canvas, 'متوازيان', Offset(18, 6), Colors.white70, 12);
    _text(canvas, '$angle°', Offset(size.width * .45, y1 - 28), orange, 13);
    _text(canvas, '${180 - angle}°', Offset(size.width * .55, y2 + 9), Colors.white, 13);
  }

  @override
  bool shouldRepaint(covariant ParallelPainter oldDelegate) => oldDelegate.angle != angle;
}

class TrianglePainter extends CustomPainter {
  /// زوايا المثلث بالدرجات: a عند الرأس الأيسر، b عند الأيمن، c عند العلوي.
  final double a, b, c;
  TrianglePainter(this.a, this.b, this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final ra = a * math.pi / 180;
    final rb = b * math.pi / 180;
    // قاعدة طولها 1: ارتفاع الرأس العلوي وموضعه الأفقي من قانون الجيب.
    final height = math.sin(ra) * math.sin(rb) / math.sin(ra + rb);
    final apexX = height * math.cos(ra) / math.sin(ra);
    final minX = math.min(0.0, apexX);
    final maxX = math.max(1.0, apexX);
    final scale = math.min((size.width - 40) / (maxX - minX), (size.height - 56) / height);
    final originX = (size.width - (maxX - minX) * scale) / 2 - minX * scale;
    final baseY = size.height - 22;
    final p2 = Offset(originX, baseY);
    final p3 = Offset(originX + scale, baseY);
    final p1 = Offset(originX + apexX * scale, baseY - height * scale);
    final path = Path()..moveTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..lineTo(p3.dx, p3.dy)..close();
    canvas.drawPath(path, Paint()..color = aqua.withValues(alpha: .12)..style = PaintingStyle.fill);
    canvas.drawPath(path, Paint()..color = orange..style = PaintingStyle.stroke..strokeWidth = 4..strokeJoin = StrokeJoin.round);
    _text(canvas, '${a.round()}°', Offset(p2.dx + 8, p2.dy - 24), Colors.white, 14);
    _text(canvas, '${b.round()}°', Offset(p3.dx - 40, p3.dy - 24), Colors.white, 14);
    _text(canvas, '${c.round()}°', Offset(p1.dx - 14, p1.dy + 10), Colors.white, 14);
  }

  @override
  bool shouldRepaint(covariant TrianglePainter oldDelegate) => oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c;
}

class QuadrilateralPainter extends CustomPainter {
  final bool parallelogram;
  QuadrilateralPainter(this.parallelogram);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (parallelogram) {
      path.moveTo(size.width * .18, size.height * .22);
      path.lineTo(size.width * .82, size.height * .22);
      path.lineTo(size.width * .68, size.height * .78);
      path.lineTo(size.width * .04, size.height * .78);
    } else {
      path.moveTo(size.width * .18, size.height * .2);
      path.lineTo(size.width * .82, size.height * .2);
      path.lineTo(size.width * .82, size.height * .8);
      path.lineTo(size.width * .18, size.height * .8);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = aqua.withValues(alpha: .17));
    canvas.drawPath(path, Paint()..color = orange..style = PaintingStyle.stroke..strokeWidth = 4);
    _text(canvas, parallelogram ? 'متوازي أضلاع' : 'مستطيل', Offset(size.width * .35, size.height * .86), Colors.white, 13);
    if (!parallelogram) {
      for (final p in [Offset(size.width * .18, size.height * .2), Offset(size.width * .82, size.height * .2), Offset(size.width * .82, size.height * .8), Offset(size.width * .18, size.height * .8)]) {
        canvas.drawCircle(p, 4, Paint()..color = aqua);
      }
    }
  }

  @override
  bool shouldRepaint(covariant QuadrilateralPainter oldDelegate) => oldDelegate.parallelogram != parallelogram;
}

class PolygonPainter extends CustomPainter {
  final int sides;
  PolygonPainter(this.sides);
  @override
  void paint(Canvas canvas, Size size) {
    final center=Offset(size.width/2,size.height/2); final r=math.min(size.width*.34,size.height*.42).toDouble();
    final path=Path();
    for(var i=0;i<sides;i++) {
      final a=-math.pi/2+2*math.pi*i/sides; final p=Offset(center.dx+r*math.cos(a),center.dy+r*math.sin(a));
      if(i==0) path.moveTo(p.dx,p.dy); else path.lineTo(p.dx,p.dy);
    }
    path.close();
    canvas.drawPath(path,Paint()..color=aqua.withValues(alpha:.14));
    canvas.drawPath(path,Paint()..color=orange..style=PaintingStyle.stroke..strokeWidth=4);
    canvas.drawCircle(center,4,Paint()..color=Colors.white70);
  }
  @override
  bool shouldRepaint(covariant PolygonPainter oldDelegate) => oldDelegate.sides!=sides;
}

class CoordinatePainter extends CustomPainter {
  final double x,y;
  CoordinatePainter(this.x,this.y);

  /// طول وحدة الشبكة بالبكسل؛ يُستخدم في الرسم وفي تحويل اللمس إلى إحداثيات.
  static double unitFor(Size size) => math.min((size.width-34)/10,(size.height-30)/10).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    final unit=unitFor(size); final center=Offset(size.width/2,size.height/2);
    final grid=Paint()..color=Colors.white.withValues(alpha:.13)..strokeWidth=1;
    for(var i=-5;i<=5;i++) {
      final gx=center.dx+i*unit; final gy=center.dy+i*unit;
      canvas.drawLine(Offset(gx,8),Offset(gx,size.height-8),grid);
      canvas.drawLine(Offset(8,gy),Offset(size.width-8,gy),grid);
    }
    final axes=Paint()..color=Colors.white70..strokeWidth=2.5;
    canvas.drawLine(Offset(8,center.dy),Offset(size.width-8,center.dy),axes);
    canvas.drawLine(Offset(center.dx,8),Offset(center.dx,size.height-8),axes);
    final point=Offset(center.dx+x*unit,center.dy-y*unit);
    canvas.drawLine(point,Offset(point.dx,center.dy),Paint()..color=orange.withValues(alpha:.7)..strokeWidth=2);
    canvas.drawLine(point,Offset(center.dx,point.dy),Paint()..color=orange.withValues(alpha:.7)..strokeWidth=2);
    canvas.drawCircle(point,8,Paint()..color=orange);
    canvas.drawCircle(point,13,Paint()..color=orange.withValues(alpha:.3));
    _text(canvas,'س',Offset(size.width-16,center.dy+5),Colors.white,12);
    _text(canvas,'ص',Offset(center.dx+7,4),Colors.white,12);
  }
  @override
  bool shouldRepaint(covariant CoordinatePainter oldDelegate) => oldDelegate.x!=x || oldDelegate.y!=y;
}

void _text(Canvas canvas, String text, Offset offset, Color color, double size) {
  final tp=TextPainter(text: TextSpan(text:text,style:TextStyle(color:color,fontSize:size,fontWeight:FontWeight.w800)),textDirection:TextDirection.ltr)..layout();
  tp.paint(canvas,offset);
}
