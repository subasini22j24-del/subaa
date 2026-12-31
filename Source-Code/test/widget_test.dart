import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hotel_stay_organizer/app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

    await tester.tap(find.text('Explore as a guest'));
    await tester.pumpAndSettle();
    expect(find.text('Make room for\na little getaway.'), findsOneWidget);
    expect(find.text('Next up'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('My stays'), findsOneWidget);
    expect(find.text('Add a stay'), findsOneWidget);
  });

  testWidgets('Reservations can be filtered between upcoming and past stays',
      (tester) async {
    await tester.pumpWidget(const StaywiseApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore as a guest'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My stays'));
    await tester.pumpAndSettle();
    expect(find.text('The Ritz-Carlton, Kyoto'), findsOneWidget);

    await tester.tap(find.text('Past stays'));
    await tester.pumpAndSettle();
    expect(find.text('Memmo Alfama'), findsOneWidget);
  });
}
