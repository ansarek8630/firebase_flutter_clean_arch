import 'package:firebase_flutter_clean_arch/features/invoice/presentation/widgets/invoice_action_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('invoice actions expand from the bottom arrow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: InvoiceActionMenu(
              canRecordPayment: true,
              onRecordPayment: () {},
              onSharePdf: () {},
              onPrintPdf: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.byTooltip('Show invoice actions'), findsOneWidget);
    expect(find.byTooltip('Record payment'), findsNothing);
    expect(find.byTooltip('Share PDF'), findsNothing);
    expect(find.byTooltip('Print PDF'), findsNothing);

    await tester.tap(find.byTooltip('Show invoice actions'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Record payment'), findsOneWidget);
    expect(find.byTooltip('Share PDF'), findsOneWidget);
    expect(find.byTooltip('Print PDF'), findsOneWidget);
  });
}
