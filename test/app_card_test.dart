import 'package:firebase_flutter_clean_arch/core/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppCard provides Material for ListTile colors and ink', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppCard(
            child: ListTile(
              tileColor: Colors.red,
              title: const Text('Tap me'),
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Tap me'));
    expect(tapped, isTrue);
  });
}
