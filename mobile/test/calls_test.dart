import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/core/models/call_model.dart';
import 'package:chattrix/screens/calls/calls_screen.dart';
import 'package:chattrix/screens/calls/widgets/calls_header.dart';
import 'package:chattrix/screens/calls/widgets/stay_connected_banner.dart';
import 'package:chattrix/screens/calls/widgets/call_filter_chips.dart';
import 'package:chattrix/screens/calls/widgets/make_call_fab.dart';
import 'package:chattrix/screens/chats/widgets/chattrix_bottom_nav.dart';

void main() {
  final sampleTestCalls = [
    CallModel(
      id: 1,
      callType: 'VOICE',
      status: 'COMPLETED',
      direction: 'OUTGOING',
      duration: 756, // 12:36
      startedAt: DateTime.now(),
      callerName: 'Me',
      otherName: 'Priya Sharma',
      otherUsername: 'priyasharma',
      isOnline: true,
    ),
    CallModel(
      id: 2,
      callType: 'VOICE',
      status: 'COMPLETED',
      direction: 'INCOMING',
      duration: 494, // 08:14
      startedAt: DateTime.now().subtract(const Duration(days: 1)),
      callerName: 'Arun Kumar',
      otherName: 'Me',
      callerUsername: 'arunkumar',
    ),
    CallModel(
      id: 3,
      callType: 'VIDEO',
      status: 'COMPLETED',
      direction: 'INCOMING',
      duration: 2061, // 34:21
      startedAt: DateTime.now().subtract(const Duration(days: 1)),
      callerName: 'Project Team',
      otherName: 'Me',
      isGroupCall: true,
    ),
    CallModel(
      id: 4,
      callType: 'VOICE',
      status: 'MISSED',
      direction: 'INCOMING',
      duration: 0,
      startedAt: DateTime.now().subtract(const Duration(days: 3)),
      callerName: 'Sneha Iyer',
      otherName: 'Me',
      callerUsername: 'snehaiyer',
      isOnline: true,
    ),
  ];

  testWidgets('CallsScreen renders complete branding, banner, filter chips, call list and actions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: CallsScreen(initialCalls: sampleTestCalls),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Verify Header
    expect(find.byType(CallsHeader), findsOneWidget);
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);

    // 2. Verify Promotional Banner
    expect(find.byType(StayConnectedBanner), findsOneWidget);
    expect(find.text('Stay Connected'), findsOneWidget);
    expect(find.text('Clear Calls. Closer People.'), findsOneWidget);
    expect(find.text('Good Conversations'), findsOneWidget);

    // 3. Verify Filter Chips
    expect(find.byType(CallFilterChips), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('Incoming'), findsOneWidget);
    expect(find.text('Outgoing'), findsOneWidget);

    // 4. Verify Subheader
    expect(find.text('Recent Calls'), findsOneWidget);
    expect(find.text('Clear All'), findsOneWidget);

    // 5. Verify Call items
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('Outgoing Call'), findsOneWidget);
    expect(find.text('12:36'), findsOneWidget);

    expect(find.text('Arun Kumar'), findsOneWidget);
    expect(find.text('Incoming Call'), findsOneWidget);

    expect(find.text('Project Team'), findsOneWidget);
    expect(find.text('Group Call'), findsOneWidget);

    expect(find.text('Sneha Iyer'), findsOneWidget);
    expect(find.text('Missed Call'), findsOneWidget);

    // 6. Verify FAB and Bottom Nav
    expect(find.byType(MakeCallFab), findsOneWidget);
    expect(find.text('Make a Call'), findsWidgets);
    expect(find.byType(ChattrixBottomNav), findsOneWidget);
  });

  testWidgets('CallsScreen filtering to Missed shows only missed calls', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: CallsScreen(initialCalls: sampleTestCalls),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap 'Missed' chip
    await tester.tap(find.text('Missed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Sneha Iyer'), findsOneWidget);
    expect(find.text('Missed Call'), findsOneWidget);

    // Outgoing / non-missed should not be displayed
    expect(find.text('Priya Sharma'), findsNothing);
    expect(find.text('Arun Kumar'), findsNothing);
  });

  testWidgets('CallsScreen displays clean empty state when no calls exist', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: CallsScreen(initialCalls: []),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('No recent calls'), findsOneWidget);
    expect(find.text('Your recent calls will appear here.'), findsOneWidget);
  });
}
