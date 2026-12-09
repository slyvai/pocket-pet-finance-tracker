import 'package:flutter/services.dart';

/// Memformat input angka menjadi 100.000 saat user mengetik.
class RupiahInputFormatter extends TextInputFormatter {
  static String format(int value) {
    final s = value.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    digits = digits.replaceFirst(RegExp(r'^0+(?=\d)'), ''); // hapus nol di depan
    final text = format(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}


double parseRupiah(String text) =>
    double.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;