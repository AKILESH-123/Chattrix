import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chattrix/screens/splash/splash_screen.dart';
import 'package:chattrix/screens/splash/widgets/chattrix_logo.dart';
import 'package:chattrix/screens/splash/widgets/chat_illustration.dart';
import 'package:chattrix/screens/splash/widgets/bottom_wave.dart';

void main() {
  testWidgets('SplashScreen renders all required branding elements and hierarchy',
      (WidgetTester tester) async {
    // Set standard mobile device screen dimensions (e.g. 390x844 iPhone 13/14/15)
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );

    // Initial frame
    await tester.pump(const Duration(milliseconds: 200));

    // Verify presence of Chattrix brand logo
    expect(find.byType(ChattrixLogo), findsOneWidget);

    // Verify Chattrix typography text
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);
    expect(find.text('More than Messages'), findsOneWidget);
    expect(find.text("It's People"), findsOneWidget);

    // Verify main 3D illustration and bottom waves
    expect(find.byType(MainChatIllustration), findsOneWidget);
    expect(find.byType(BottomLavenderWaves), findsOneWidget);

    // Verify loading message
    expect(find.text('Building a more connected world'), findsOneWidget);

    // Advance animation smoothly
    await tester.pump(const Duration(milliseconds: 1000));
  });

  testWidgets('SplashScreen adapts gracefully on small screens without overflow',
      (WidgetTester tester) async {
    // Test on a small 320x568 screen (e.g. iPhone SE / small Android)
    tester.view.physicalSize = const Size(320 * 2, 568 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byType(ChattrixLogo), findsOneWidget);
  });
}
