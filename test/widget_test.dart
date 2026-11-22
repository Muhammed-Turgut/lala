import 'package:flutter_test/flutter_test.dart';
import 'package:lala/main.dart';

void main() {
  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify app builds without crashing
    expect(find.byType(MyApp), findsOneWidget);
  });
}
