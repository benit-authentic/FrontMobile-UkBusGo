import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontbus/screens/welcome_page.dart';

void main() {
  testWidgets('welcome page displays the app name and greeting', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomePage()));

    expect(find.text('UK BUS GO'), findsOneWidget);
    expect(find.text('Bienvenue'), findsOneWidget);
  });
}
