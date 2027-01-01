import 'package:erp_juan/views/company_info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('company profile shows only configured company facts', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CompanyInfoScreen()),
    );

    expect(find.text('ERP Juan'), findsOneWidget);
    expect(find.text('Compras, ventas e inventario'), findsOneWidget);
    expect(find.text('Local y sin conexión'), findsOneWidget);
    expect(find.text('Euro (€)'), findsOneWidget);
    expect(find.text('IVA fijo del 21%'), findsOneWidget);
    expect(find.text('Stock validado en cada venta'), findsOneWidget);
  });
}
