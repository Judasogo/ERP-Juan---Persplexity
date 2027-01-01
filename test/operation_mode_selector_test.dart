import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:erp_juan/views/operation_mode_selector.dart';

void main() {
  testWidgets('venta and purchase controls invoke their own actions', (tester) async {
    var selectedMode = 'VENTA';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => OperationModeSelector(
              isSale: selectedMode == 'VENTA',
              onSaleSelected: () => setState(() => selectedMode = 'VENTA'),
              onPurchaseSelected: () => setState(() => selectedMode = 'COMPRA'),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Nueva Venta'), findsOneWidget);
    expect(find.text('Nueva Compra'), findsOneWidget);

    await tester.tap(find.text('Nueva Compra'));
    await tester.pumpAndSettle();
    expect(selectedMode, 'COMPRA');

    await tester.tap(find.text('Nueva Venta'));
    await tester.pumpAndSettle();
    expect(selectedMode, 'VENTA');
  });
}
