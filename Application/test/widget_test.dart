import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartwear/src/core/di/providers.dart';
import 'package:smartwear/src/features/auth/presentation/sign_in_page.dart';

void main() {
  testWidgets('sign in screen loads', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: SignInPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('SmartWear'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
