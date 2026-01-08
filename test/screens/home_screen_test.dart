import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roboflow/features/detection/screens/home_screen.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    testWidgets('HomeScreen renders with bottom navigation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomeScreen())),
      );

      // Verify bottom navigation is present
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // Verify 4 navigation items
      expect(find.byType(BottomNavigationBarItem), findsWidgets);
    });

    testWidgets('HomeScreen displays dashboard content', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomeScreen())),
      );

      // Verify welcome text is present
      expect(find.text('Selamat Datang'), findsWidgets);

      // Verify CTA button is present
      expect(find.text('Mulai Deteksi Sekarang'), findsWidgets);
    });

    testWidgets('Bottom navigation tap changes screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomeScreen())),
      );

      // Initially on home screen
      expect(find.text('Dashboard'), findsWidgets);

      // Tap detection tab (index 1)
      await tester.tap(find.byIcon(Icons.camera_alt));
      await tester.pumpAndSettle();

      // Should show detection screen
      expect(find.text('Deteksi Buah'), findsWidgets);
    });

    testWidgets('AppBar title changes with selected tab', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomeScreen())),
      );

      // Check initial appbar title
      expect(find.text('Dashboard'), findsWidgets);

      // Tap history tab
      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();

      expect(find.text('Riwayat'), findsWidgets);
    });

    testWidgets('Home button is always available in navigation', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomeScreen())),
      );

      // Find home icon in bottom nav
      expect(find.byIcon(Icons.home), findsWidgets);

      // Tap on different tabs
      await tester.tap(find.byIcon(Icons.camera_alt));
      await tester.pumpAndSettle();

      // Home icon should still be present
      expect(find.byIcon(Icons.home), findsWidgets);
    });
  });
}
