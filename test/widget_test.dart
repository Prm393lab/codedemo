// Basic Flutter widget test for Gun Demo App
// Testing MVVM + Riverpod setup

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:demo/main.dart';

void main() {
  testWidgets('Gun Demo App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: GunDemoApp(),
      ),
    );

    // Wait for the app to load
    await tester.pump();

    // Verify that our app loads and shows the gun collection screen
    expect(find.text('Gun Collection Demo'), findsOneWidget);

    // Verify that demo info banner exists
    expect(find.text('Demo MVVM + Riverpod: HTTP requests, JSON parsing, async/await, exception handling'), findsOneWidget);

    // Wait a bit more for any async operations
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Gun Demo App ProviderScope test', (WidgetTester tester) async {
    // Test that ProviderScope is properly set up
    await tester.pumpWidget(
      const ProviderScope(
        child: GunDemoApp(),
      ),
    );

    // The app should build without errors
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}