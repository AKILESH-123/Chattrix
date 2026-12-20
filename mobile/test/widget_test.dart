import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chattrix/main.dart';

void main() {
  testWidgets('ChattrixApp builds without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ChattrixApp(),
      ),
    );
    expect(find.byType(ChattrixApp), findsOneWidget);
    // Pump animation frames to ensure clean state
    await tester.pump(const Duration(milliseconds: 100));
  });
}
