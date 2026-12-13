/// Indian grouping with ₹ (48,500 · 1,00,000) — same as `toLocaleString('en-IN')`.
String rupees(num n) {
  final neg = n < 0;
  final s = n.abs().round().toString();
  String out;
  if (s.length <= 3) {
    out = s;
  } else {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    out = '${parts.join(',')},$last3';
  }
  return '${neg ? '-' : ''}₹$out';
}

String pad2(int n) => n.toString().padLeft(2, '0');
