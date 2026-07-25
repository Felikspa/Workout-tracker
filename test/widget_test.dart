// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';

import 'package:muscleclock/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MuscleClockApp());

    // Verify that the app loads
    expect(find.text('Muscle Clock'), findsOneWidget);
  });
}
