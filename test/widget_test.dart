import 'package:flutter_test/flutter_test.dart';
import 'package:erp_juan/main.dart';

void main() {
  testWidgets('La aplicación ERP Juan se inicia', (tester) async {
    await tester.pumpWidget(const ErpJuanApp());

    expect(find.byType(ErpJuanApp), findsOneWidget);
  });
}
