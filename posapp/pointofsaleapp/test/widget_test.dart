import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointofsaleapp/data.dart';
import 'package:pointofsaleapp/main.dart';

void main() {
  testWidgets('a sale moves from products through payment to the dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const PosApp());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();

    final originalStock = Store.instance.products.first.stock;
    await tester.tap(find.byIcon(Icons.add_circle).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete Sale'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pay Now'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Successful'), findsOneWidget);
    expect(Store.instance.products.first.stock, originalStock - 1);
    expect(Store.instance.transactions.first.title, 'Cash Sale');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Good Morning,'), findsOneWidget);
  });
}
