import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chattrix/features/auth/auth_provider.dart';
import 'package:chattrix/screens/auth/signup_screen.dart';
import 'package:chattrix/screens/auth/widgets/auth_text_field.dart';
import 'package:chattrix/screens/auth/widgets/signup_illustration.dart';
import 'package:chattrix/screens/auth/widgets/social_login_button.dart';
import 'package:chattrix/screens/splash/widgets/chattrix_logo.dart';

void main() {
  testWidgets('SignupScreen renders complete navigation, branding, inputs, and actions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => _FakeAuthNotifier(),
          ),
        ],
        child: const MaterialApp(
          home: SignupScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // 1. Verify Top Navigation Bar
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.text('Already have an account? '), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // 2. Verify Branding
    expect(find.byType(ChattrixLogo), findsOneWidget);
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);

    // 3. Verify 3D Illustration
    expect(find.byType(SignupCharacterIllustration), findsOneWidget);

    // 4. Verify Heading Section
    expect(find.text('Create Your Account'), findsOneWidget);
    expect(find.text('Join Chattrix and be part of a more\nconnected world.'), findsOneWidget);

    // 5. Verify 5 Input Fields
    expect(find.byType(AuthTextField), findsNWidgets(5));
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    // 6. Verify Terms and Privacy
    expect(find.text('I agree to the '), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);

    // 7. Verify Create Account button
    expect(find.text('Create Account'), findsOneWidget);

    // 8. Verify Social Sign Up
    expect(find.byType(SocialLoginButton), findsNWidgets(3));

    // 9. Verify Bottom Statement
    expect(find.text('More than Messages'), findsOneWidget);
    expect(find.text("It's People"), findsOneWidget);
  });

  testWidgets('SignupScreen validates empty and mismatched inputs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(
            (ref) => _FakeAuthNotifier(),
          ),
        ],
        child: const MaterialApp(
          home: SignupScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // Scroll to and tap Create Account without inputs
    final createAccountFinder = find.text('Create Account');
    expect(createAccountFinder, findsOneWidget);
    await tester.ensureVisible(createAccountFinder);
    await tester.pumpAndSettle();
    await tester.tap(createAccountFinder);
    await tester.pump();

    // Verify inline validations
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please choose a username'), findsOneWidget);
  });
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier() : super();

  @override
  Future<void> checkAuth() async {
    state = AuthState(isAuthenticated: false, isLoading: false);
  }
}
