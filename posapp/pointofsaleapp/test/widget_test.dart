import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointofsaleapp/data.dart';
import 'package:pointofsaleapp/main.dart';
import 'package:pointofsaleapp/theme.dart';

void main() {
  testWidgets('settings options stay on the page and dark mode updates theme', (
    tester,
  ) async {
    AppThemeController.isDarkMode.value = false;
    addTearDown(() => AppThemeController.isDarkMode.value = false);

    await tester.pumpWidget(const PosApp());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inventory Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Inventory'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('App Preferences'));
    await tester.tap(find.text('App Preferences'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.darkTheme?.scaffoldBackgroundColor, const Color(0xFF080808));
  });

  testWidgets('payment settings can remove and restore a payment method', (
    tester,
  ) async {
    await tester.pumpWidget(const PosApp());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Credit / Debit Card'));
    await tester.pumpAndSettle();
    expect(find.text('Credit / Debit Card removed'), findsOneWidget);
    expect(find.text('Removed'), findsOneWidget);
    expect(Store.instance.isPaymentMethodEnabled('Card'), isFalse);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Credit / Debit Card'));
    await tester.pumpAndSettle();
    expect(Store.instance.isPaymentMethodEnabled('Card'), isTrue);
    expect(find.text('Credit / Debit Card restored'), findsOneWidget);
    expect(find.text('Available'), findsNWidgets(3));
  });

  testWidgets('the dashboard welcomes the person by their entered name', (
    tester,
  ) async {
    await tester.pumpWidget(const PosApp());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Martha Nankanja');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Good Morning, Martha Nankanja'), findsOneWidget);
  });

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
