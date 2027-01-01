const double kIvaRate = 0.21;

double conIva(double base) => base * (1 + kIvaRate);

double sinIva(double total) => total / (1 + kIvaRate);

double ivaDeTotal(double total) => total - sinIva(total);

String fmtEuro(num amount) =>
    '${amount.toStringAsFixed(2).replaceAll('.', ',')} €';

bool isValidEuroInput(String value) =>
    RegExp(r'^\d+(?:[,.]\d{1,2})?$').hasMatch(value.trim());

double parseEuro(String value) {
  final normalized = value.trim().replaceAll(' ', '');
  final decimalSeparator = normalized.lastIndexOf(RegExp(r'[,.]'));
  if (decimalSeparator < 0) return double.tryParse(normalized) ?? 0;
  final integer = normalized.substring(0, decimalSeparator).replaceAll(RegExp(r'[,.]'), '');
  final fraction = normalized.substring(decimalSeparator + 1);
  return double.tryParse('$integer.$fraction') ?? 0;
}
