import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/screens/settings/settings_screen.dart';
import 'package:chattrix/screens/settings/widgets/profile_settings_card.dart';
import 'package:chattrix/screens/settings/appearance_settings_screen.dart';
import 'package:chattrix/core/models/user_model.dart';


void main() {
  testWidgets('SettingsScreen renders top header, banner, profile card, card groups, and logout card', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SettingsScreen(),
        ),
      ),
    );

    await tester.pump();

    // Verify Brand Header
    expect(find.text('Chattrix'), findsNothing); // It's RichText with Chatt + rix
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);

    // Verify Title & Subtitle in Banner
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Your Privacy'), findsOneWidget);
    expect(find.text('Our Priority'), findsOneWidget);

    // Verify Settings Sections
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Privacy & Security'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Chats'), findsAtLeastNWidgets(1));
    expect(find.text('Calls'), findsAtLeastNWidgets(1));
    expect(find.text('Contacts'), findsAtLeastNWidgets(1));

    // Scroll down to reveal subsequent cards
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Data & Storage'), findsOneWidget);
    expect(find.text('Help & Support'), findsOneWidget);
    expect(find.text('About Chattrix'), findsOneWidget);

    // Scroll down to reveal Logout Card
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();

    // Verify Logout Card
    expect(find.text('Log Out'), findsOneWidget);
    expect(find.text('Sign out from your account'), findsOneWidget);

  });

  testWidgets('ProfileSettingsCard displays user details accurately', (WidgetTester tester) async {
    final testUser = UserModel(
      id: 1,
      uuid: 'user-uuid-1',
      email: 'rohan@example.com',
      role: 'USER',
      fullName: 'Rohan Sharma',
      username: 'rohan.s',
      about: "Hey there! I'm using Chattrix 💜",
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileSettingsCard(
            user: testUser,
            onTap: () {},
            onCameraTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Rohan Sharma'), findsOneWidget);
    expect(find.text('@rohan.s'), findsOneWidget);
    expect(find.text("Hey there! I'm using Chattrix 💜"), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });

  testWidgets('AppearanceSettingsScreen renders theme options', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AppearanceSettingsScreen(),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Light Theme (Default)'), findsOneWidget);
    expect(find.text('Dark Theme'), findsOneWidget);
    expect(find.text('System Default'), findsOneWidget);
  });
}
