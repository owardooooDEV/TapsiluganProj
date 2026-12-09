import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapsihan_pos/app.dart';

void main() {
  testWidgets(
    'Completing a Tapsilog order deducts inventory and updates summary (tablet landscape 150% font scale)',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: TapsihanApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Add Tapsilog on POS screen
      expect(find.text('Tapsilog'), findsOneWidget);
      await tester.tap(find.text('Tapsilog'));
      await tester.pumpAndSettle();

      expect(find.text('×1'), findsOneWidget);
      expect(find.text('1 item'), findsOneWidget);

      // Let the 1.5s top toast dismiss cleanly
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // 2. Complete order with ₱100 bill -> ₱5 change
      await tester.tap(find.text('Complete Order'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('₱100'));
      await tester.pumpAndSettle();
      expect(find.text('₱5'), findsOneWidget);

      await tester.tap(find.text('Confirm & Save'));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Cart resets after completion
      expect(find.text('0 items'), findsOneWidget);

      // 3. Switch to Inventory tab and verify deduction
      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();

      expect(find.text('23 servings'), findsOneWidget);
      expect(find.text('35 pcs'), findsOneWidget);

      // 4. Switch to Menu tab at 150% scale
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(find.text('Add Meal'), findsOneWidget);

      // 5. Switch to Summary tab and verify Today's orders count increased (3 -> 4)
      await tester.tap(find.text('Summary'));
      await tester.pumpAndSettle();
      expect(find.text('4 orders'), findsOneWidget);
    },
  );

  testWidgets(
    'Phone portrait layout renders all tabs without overflow at 150% font scale',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: TapsihanApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Tapsilog and verify phone bottom bar label
      await tester.tap(find.text('Tapsilog'));
      await tester.pumpAndSettle();
      expect(find.text('View Order (1 item) ₱95'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Visit Menu, Inventory, Summary
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Summary'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Tablet portrait layout renders all tabs without overflow at 150% font scale',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: TapsihanApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Summary'));
      await tester.pumpAndSettle();
    },
  );
}
