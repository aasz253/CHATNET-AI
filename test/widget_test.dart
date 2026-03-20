import 'package:flutter_test/flutter_test.dart';
import 'package:chatnet/app.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ChatNetApp());

    // Basic check to see if the app starts
    expect(find.byType(ChatNetApp), findsOneWidget);
  });
}

