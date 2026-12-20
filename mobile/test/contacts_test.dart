import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chattrix/core/models/contact_model.dart';
import 'package:chattrix/screens/contacts/contacts_screen.dart';
import 'package:chattrix/screens/contacts/widgets/contacts_header.dart';
import 'package:chattrix/screens/contacts/widgets/your_people_banner.dart';
import 'package:chattrix/screens/contacts/widgets/add_contact_card.dart';
import 'package:chattrix/screens/contacts/widgets/contact_filter_chips.dart';
import 'package:chattrix/screens/contacts/widgets/contact_list_item.dart';
import 'package:chattrix/screens/contacts/widgets/contact_request_item.dart';
import 'package:chattrix/screens/contacts/widgets/add_contact_fab.dart';

void main() {
  testWidgets('ContactsHeader renders branding and action buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactsHeader(
            onSearchTap: () {},
            onMoreTap: () {},
            onProfileTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);
    expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);
    expect(find.byType(ContactsHeader), findsOneWidget);
  });

  testWidgets('YourPeopleBanner renders heading, subtitle, and badge text', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: YourPeopleBanner(),
        ),
      ),
    );

    expect(find.text('Your People'), findsOneWidget);
    expect(find.text('Add contacts and start\nmeaningful conversations.'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
    expect(find.byType(YourPeopleBanner), findsOneWidget);
  });

  testWidgets('AddContactCard renders title, subtitle, input, and Add button', (WidgetTester tester) async {
    String? addedEmail;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddContactCard(
            onAddContact: (email) async {
              addedEmail = email;
            },
          ),
        ),
      ),
    );

    expect(find.text('Add Contact by Email'), findsOneWidget);
    expect(find.text('Enter their email address to find and add them'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);

    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);
    await tester.enterText(textField, 'test@example.com');
    await tester.pump();

    final addButton = find.text('Add');
    await tester.tap(addButton);
    await tester.pump();

    expect(addedEmail, 'test@example.com');
  });

  testWidgets('ContactFilterChips renders all 4 tabs and request badge', (WidgetTester tester) async {
    String selected = 'All';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return ContactFilterChips(
                selectedFilter: selected,
                requestCount: 2,
                onFilterSelected: (val) {
                  setState(() => selected = val);
                },
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('All'), findsOneWidget);
    expect(find.text('My Contacts'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // Badge count
    expect(find.text('Blocked'), findsOneWidget);

    await tester.tap(find.text('Requests'));
    await tester.pump();
    expect(selected, 'Requests');
  });

  testWidgets('ContactListItem displays user info, online status, and action buttons', (WidgetTester tester) async {
    final contact = ContactModel(
      id: 1,
      fullName: 'Aaradhya Mehta',
      username: 'aaradhya',
      email: 'aaradhya@example.com',
      onlineStatus: 'ONLINE',
      isOnline: true,
    );

    bool messageTapped = false;
    bool voiceCallTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactListItem(
            contact: contact,
            onMessage: () => messageTapped = true,
            onVoiceCall: () => voiceCallTapped = true,
            onVideoCall: () {},
            onViewProfile: () {},
            onRemove: () {},
            onBlock: () {},
          ),
        ),
      ),
    );

    expect(find.text('Aaradhya Mehta'), findsOneWidget);
    expect(find.text('@aaradhya'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_rounded), findsOneWidget);
    expect(find.byIcon(Icons.call_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chat_bubble_rounded));
    await tester.pump();
    expect(messageTapped, isTrue);

    await tester.tap(find.byIcon(Icons.call_rounded));
    await tester.pump();
    expect(voiceCallTapped, isTrue);
  });

  testWidgets('ContactRequestItem displays incoming request with Accept and Reject buttons', (WidgetTester tester) async {
    bool accepted = false;
    bool rejected = false;

    final request = {
      'id': 101,
      'sender_id': 201,
      'receiver_id': 1,
      'status': 'PENDING',
      'sender': {
        'id': 201,
        'fullName': 'Rohan Das',
        'username': 'rohand',
        'email': 'rohan@example.com',
      }
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactRequestItem(
            request: request,
            isIncoming: true,
            onAccept: () => accepted = true,
            onReject: () => rejected = true,
          ),
        ),
      ),
    );

    expect(find.text('Rohan Das'), findsOneWidget);
    expect(find.text('@rohand'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);

    await tester.tap(find.text('Accept'));
    await tester.pump();
    expect(accepted, isTrue);

    await tester.tap(find.text('Reject'));
    await tester.pump();
    expect(rejected, isTrue);
  });

  testWidgets('AddContactFab renders person-add icon and handles taps', (WidgetTester tester) async {
    bool fabTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddContactFab(
            onPressed: () => fabTapped = true,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.person_add_alt_1_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.person_add_alt_1_rounded));
    await tester.pumpAndSettle();
    expect(fabTapped, isTrue);
  });

  testWidgets('ContactsScreen renders in isTabMode without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContactsScreen(isTabMode: true),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ContactsHeader), findsOneWidget);
    expect(find.text('Connect. Chat. Stay Close.'), findsOneWidget);
    expect(find.text('Your People'), findsOneWidget);
    expect(find.text('Add Contact by Email'), findsOneWidget);
  });
}
