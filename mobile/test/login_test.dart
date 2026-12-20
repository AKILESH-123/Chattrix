import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chattrix/core/theme/app_theme.dart';
import 'package:chattrix/features/auth/auth_provider.dart';
import 'package:chattrix/screens/auth/login_screen.dart';
import 'package:chattrix/screens/auth/widgets/login_illustration.dart';
import 'package:chattrix/screens/auth/widgets/login_text_field.dart';
import 'package:chattrix/screens/auth/widgets/social_login_button.dart';
import 'package:chattrix/screens/splash/widgets/chattrix_logo.dart';

void main() {
  testWidgets('LoginScreen renders complete branding, fields, and actions',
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
          home: LoginScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // 1. Verify Top Branding
    expect(find.byType(ChattrixLogo), findsOneWidget);
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);

    // 2. Verify 3D Illustration
    expect(find.byType(LoginCharacterIllustration), findsOneWidget);

    // 3. Verify Welcome Section
    expect(find.text('Welcome Back!'), findsOneWidget);

    // 4. Verify Input Fields (Email & Password)
    expect(find.byType(LoginTextField), findsNWidgets(2));
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);

    // 5. Verify Remember Me & Forgot Password
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // 6. Verify Sign In Button
    expect(find.text('Sign In'), findsOneWidget);

    // 7. Verify Social Logins
    expect(find.byType(SocialLoginButton), findsNWidgets(3));

    // 8. Verify Sign Up prompt
    expect(find.text('Sign Up'), findsOneWidget);

    // 9. Verify Bottom statement
    expect(find.text('More than Messages'), findsOneWidget);
    expect(find.text("It's People"), findsOneWidget);
  });

  testWidgets('LoginScreen inline validation works on empty inputs',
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
          home: LoginScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // Tap Sign In without filling form
    final signInFinder = find.text('Sign In');
    expect(signInFinder, findsOneWidget);
    await tester.tap(signInFinder);
    await tester.pump();

    // Verify inline validation errors
    expect(find.text('Please enter your email address'), findsOneWidget);
  });

  testWidgets('LoginScreen renders correctly in Dark Mode with dark theme aesthetics',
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
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: const LoginScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));

    // Verify all core elements exist in Dark Mode
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.byType(LoginTextField), findsNWidgets(2));
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);
    expect(find.text("Don't have an account? "), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.byType(SocialLoginButton), findsNWidgets(3));
  });
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier() : super();

  @override
  Future<void> checkAuth() async {
    state = AuthState(isAuthenticated: false, isLoading: false);
  }
}
