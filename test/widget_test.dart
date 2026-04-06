// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:musify_app/main.dart';
import 'package:musify_app/screens/home_screen.dart';

void main() {
  testWidgets('App builds smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MusifyApp()));

    // Verify that the HomeScreen is present
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
