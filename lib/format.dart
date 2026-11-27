String money(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return v < 0 ? '-$b' : b.toString();
}

String iqd(int v) => '${money(v)} د.ع';

String two(int n) => n.toString().padLeft(2, '0');

String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

const List<String> _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

String dayLabel(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day}/${d.month}/${d.year}';

/// Parses a number typed with Latin or Arabic-Indic digits; ignores separators.
int parseInt(String text) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final b = StringBuffer();
  for (final ch in text.split('')) {
    final a = arabic.indexOf(ch);
    final p = persian.indexOf(ch);
    if (a >= 0) {
      b.write(a);
    } else if (p >= 0) {
      b.write(p);
    } else if ('0123456789'.contains(ch)) {
      b.write(ch);
    }
  }
  if (b.isEmpty) return 0;
  return int.tryParse(b.toString()) ?? 0;
}
