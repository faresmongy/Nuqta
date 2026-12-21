/// أدوات عرض الرياضيات داخل نص عربي.
///
/// المشكلة: في فقرة عربية (RTL) يعيد محرك النص ترتيب الأرقام والعمليات،
/// فتظهر `(-5) + 8` على الشاشة بصورة `8 + (5-)`، وتظهر `3/4 - 1/2` كأنها
/// `1/2 - 3/4`. الحل: نلفّ كل تعبير رياضي داخل «عزل اتجاه» من اليسار إلى
/// اليمين (LRI ... PDI) فيبقى ترتيبه صحيحًا بينما تبقى الجملة عربية.
library;

const String _lri = '\u2066'; // Left-to-Right Isolate
const String _pdi = '\u2069'; // Pop Directional Isolate

const String _operators = '+-−–×÷=<>≤≥≠∩∪∈∉⊂⊆⇔⇒/^:|';
const String _setSymbols = '∩∪∈∉⊂⊆';
const String _openers = '({[';
const String _closers = ')}]';

/// حروف عربية مفردة تُستخدم كمتغيرات أو أسماء مجموعات.
const String _variableLetters = 'سصعلمنأبجد';

bool _isDigit(int c) =>
    (c >= 0x30 && c <= 0x39) || (c >= 0x660 && c <= 0x669) || (c >= 0x6F0 && c <= 0x6F9);
bool _isLatin(int c) => (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A);
bool _isArabicLetter(int c) => c >= 0x621 && c <= 0x64A;
bool _isSubscript(int c) => (c >= 0x2080 && c <= 0x2089) || c == 0xB2 || c == 0xB3;
bool _isSpace(int c) => c == 0x20 || c == 0xA0 || c == 0x09;

/// يلفّ التعبيرات الرياضية داخل [text] بعزل LTR دون تغيير أي حرف.
String bidiMath(String text) {
  if (text.isEmpty) return text;
  final u = text.runes.toList();
  final n = u.length;
  final out = StringBuffer();

  bool arabicAt(int i) => i >= 0 && i < n && _isArabicLetter(u[i]);

  // حرف عربي مفرد (س، ص، أ، ب ...) أو مسبوق بواو العطف: «وب».
  bool variableAt(int i) {
    if (i < 0 || i >= n || !_isArabicLetter(u[i])) return false;
    if (!_variableLetters.contains(String.fromCharCode(u[i]))) return false;
    if (arabicAt(i + 1)) return false;
    if (!arabicAt(i - 1)) return true;
    return u[i - 1] == 0x648 /* و */ && !arabicAt(i - 2);
  }

  bool conjunctionAt(int i) =>
      i >= 0 && i < n && u[i] == 0x648 && !arabicAt(i - 1) && variableAt(i + 1);

  bool digitAround(int i) => i > 0 && i + 1 < n && _isDigit(u[i - 1]) && _isDigit(u[i + 1]);

  bool isStart(int i) {
    final c = u[i];
    final ch = String.fromCharCode(c);
    if (_isDigit(c) || _isLatin(c) || _isSubscript(c)) return true;
    if (_openers.contains(ch)) return true;
    if (variableAt(i) || conjunctionAt(i)) return true;
    if ((ch == '-' || ch == '−' || ch == '+') && i + 1 < n) {
      final next = u[i + 1];
      final prevOk = i == 0 || _isSpace(u[i - 1]) || _openers.contains(String.fromCharCode(u[i - 1]));
      return prevOk && (_isDigit(next) || _openers.contains(String.fromCharCode(next)));
    }
    return false;
  }

  bool isContinue(int i) {
    final c = u[i];
    final ch = String.fromCharCode(c);
    if (_isDigit(c) || _isLatin(c) || _isSubscript(c)) return true;
    if (_operators.contains(ch) || ch == '°' || ch == '%') return true;
    if (_openers.contains(ch) || _closers.contains(ch)) return true;
    if (ch == '.' || ch == ',') return digitAround(i);
    return variableAt(i) || conjunctionAt(i);
  }

  var i = 0;
  while (i < n) {
    if (!isStart(i)) {
      out.writeCharCode(u[i]);
      i++;
      continue;
    }
    var j = i;
    var depth = 0;
    var end = i; // نهاية آخر جزء صالح (حصري)
    while (j < n) {
      final c = u[j];
      final ch = String.fromCharCode(c);
      if (_openers.contains(ch)) {
        depth++;
        j++;
        continue;
      }
      if (_closers.contains(ch)) {
        if (depth == 0) break;
        depth--;
        j++;
        if (depth == 0) end = j;
        continue;
      }
      if (c == 0x060C) {
        // الفاصلة العربية تُقبل داخل الأقواس فقط: (3، -2) و{1، 2}.
        if (depth > 0) {
          j++;
          continue;
        }
        break;
      }
      if (_isSpace(c)) {
        var k = j;
        while (k < n && _isSpace(u[k])) {
          k++;
        }
        final nextOk = k < n && (isContinue(k) || (depth > 0 && u[k] == 0x060C));
        if (nextOk && !conjunctionAt(k)) {
          j = k;
          continue;
        }
        break;
      }
      if (!isContinue(j)) break;
      final isOperator = _operators.contains(ch) || ch == '.' || ch == ',';
      j++;
      if (!isOperator && depth == 0) end = j;
      if ((ch == '°' || ch == '%') && depth == 0) end = j;
    }
    if (end <= i) {
      out.writeCharCode(u[i]);
      i++;
      continue;
    }
    final slice = u.sublist(i, end);
    final hasContent = slice.any((c) =>
        _isDigit(c) || _isLatin(c) || _isSubscript(c) || _setSymbols.contains(String.fromCharCode(c)));
    final piece = String.fromCharCodes(slice);
    out.write(hasContent ? '$_lri$piece$_pdi' : piece);
    i = end;
  }
  return out.toString();
}

/// رقم (قد يكون سالبًا) بصورة آمنة داخل نص عربي، مثل −3 أو (2، -3).
String ltrNumber(Object value) => '$_lri$value$_pdi';

/// يزيل رموز العزل (للاختبار والمقارنة).
String stripBidi(String s) => s.replaceAll(_lri, '').replaceAll(_pdi, '');
