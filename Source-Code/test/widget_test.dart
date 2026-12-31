import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_stay_organizer/app.dart';

void main() {
  testWidgets('Staywise splash transitions to the welcome screen',
      (tester) async {
    await tester.pumpWidget(const StaywiseApp());

    expect(find.text('STAYWISE'), findsOneWidget);
    expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Your next stay,\nall in one place.'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Explore as a guest'), findsOneWidget);
  });

  testWidgets('Registration option opens the account form', (tester) async {
    await tester.pumpWidget(const StaywiseApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Your name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
  });
}
