import 'package:flutter_test/flutter_test.dart';
import 'package:erp_juan/utils/money.dart';

void main() {
  group('Cálculos de IVA', () {
    test('aplica y extrae el IVA del 21%', () {
      expect(conIva(100), 121);
      expect(sinIva(121), 100);
      expect(ivaDeTotal(121), 21);
    });

    test('formatea y lee euros con coma o punto decimal', () {
      expect(fmtEuro(25), '25,00 €');
      expect(parseEuro('1.234,56'), 1234.56);
      expect(parseEuro('25.50'), 25.5);
      expect(isValidEuroInput('25,50'), isTrue);
      expect(isValidEuroInput('abc'), isFalse);
      expect(isValidEuroInput('-2'), isFalse);
    });
  });
}
