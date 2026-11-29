String formatInt(int n, String lang) {
  final sep = lang == 'ru' ? '\u202f' : ',';
  final digits = n.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) b.write(sep);
    b.write(digits[i]);
  }
  return n < 0 ? '-$b' : b.toString();
}

String formatKm(double meters, String lang) {
  final km = meters / 1000;
  final s = km >= 100 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
  return lang == 'ru' ? s.replaceAll('.', ',') : s;
}
