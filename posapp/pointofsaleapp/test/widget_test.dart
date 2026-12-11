import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointofsaleapp/auth_api.dart';
import 'package:pointofsaleapp/data.dart';
import 'package:pointofsaleapp/main.dart';
import 'package:pointofsaleapp/theme.dart';

Future<void> _signIn(WidgetTester tester, {String name = 'Test User'}) async {
  await tester.pumpWidget(PosApp(authGateway: _FakeAuthGateway()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Get Started'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login_name')), name);
  await tester.enterText(
    find.byKey(const Key('login_email')),
    'test@example.com',
  );
  await tester.enterText(find.byKey(const Key('login_password')), 'Passw0rd!');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('settings options stay on the page and dark mode updates theme', (
    tester,
  ) async {
    AppThemeController.isDarkMode.value = false;
    addTearDown(() => AppThemeController.isDarkMode.value = false);

    await _signIn(tester);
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
    await _signIn(tester);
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
    await _signIn(tester, name: 'Martha Nankanja');

    expect(find.text('Good Morning, Martha Nankanja'), findsOneWidget);
  });

  testWidgets('a sale moves from products through payment to the dashboard', (
    tester,
  ) async {
    await _signIn(tester);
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
    expect(find.text('Good Morning, Test User'), findsOneWidget);
  });

  testWidgets(
    'first-time registration requires valid details and matching passwords',
    (tester) async {
      final gateway = _FakeAuthGateway();
      await tester.pumpWidget(PosApp(authGateway: gateway));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('switch_auth_mode')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('login_password_confirmation')),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(const Key('login_name')), 'New User');
      await tester.enterText(
        find.byKey(const Key('login_email')),
        'invalid-email',
      );
      await tester.enterText(find.byKey(const Key('login_password')), 'weak');
      await tester.enterText(
        find.byKey(const Key('login_password_confirmation')),
        'different',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Use at least 6 characters.'), findsOneWidget);
      expect(gateway.registrationCalls, 0);
    },
  );

  testWidgets('three failed sign-in attempts lock the form', (tester) async {
    final gateway = _FakeAuthGateway(
      loginError: const AuthException(
        'Account locked after three failed attempts.',
        statusCode: 423,
        lockedOut: true,
      ),
    );
    await tester.pumpWidget(PosApp(authGateway: gateway));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login_name')), 'Test User');
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'test@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'Passw0rd!',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Account locked after three failed attempts.'),
      findsOneWidget,
    );
    final loginButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Login'),
    );
    expect(loginButton.onPressed, isNull);
  });
}

class _FakeAuthGateway implements AuthGateway {
  _FakeAuthGateway({this.loginError});

  final AuthException? loginError;
  int registrationCalls = 0;

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<AuthUser> login({
    required String name,
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (loginError != null) throw loginError!;
    return AuthUser(id: 'test-user', name: name, email: email);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required bool rememberMe,
  }) async {
    registrationCalls++;
    return AuthUser(id: 'test-user', name: name, email: email);
  }
}
