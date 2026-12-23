import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapsihan_pos/app.dart';
import 'package:tapsihan_pos/features/pos/payment_sheet.dart';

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

      // 1. Add Tapsilog (₱130) on POS screen
      expect(find.text('Tapsilog'), findsWidgets);
      await tester.tap(find.text('Tapsilog').first);
      await tester.pumpAndSettle();

      expect(find.text('×1'), findsOneWidget);
      expect(find.text('1 item'), findsOneWidget);

      // Let the 1.5s top toast dismiss cleanly
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // 2. Complete order with ₱200 bill -> ₱70 change
      await tester.tap(find.text('Complete Order'));
      await tester.pumpAndSettle();

      // Amount Received should default to ₱0 (not pre-filled with ₱130)
      expect(
        find.descendant(
          of: find.byType(PaymentSheet),
          matching: find.text('₱130'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(PaymentSheet),
          matching: find.text('₱0'),
        ),
        findsNWidgets(2),
      );

      await tester.tap(find.text('₱200'));
      await tester.pumpAndSettle();
      expect(find.text('₱70'), findsOneWidget);

      await tester.ensureVisible(find.text('Confirm & Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm & Save'));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Cart resets after completion
      expect(find.text('0 items'), findsOneWidget);

      // 3. Switch to Inventory tab and verify deduction
      // Beef Tapa: 20 -> 19 servings, Egg: 60 -> 59 pcs
      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('19 servings'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('19 servings'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('59 pcs'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('59 pcs'), findsOneWidget);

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

      // Tap Tapsilog (₱130) and verify phone bottom bar label
      await tester.tap(find.text('Tapsilog').first);
      await tester.pumpAndSettle();
      expect(find.text('View Order (1 item) ₱130'), findsOneWidget);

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

  testWidgets(
    'GCash payment hides number pad, saves optional ref digits, and updates Summary split',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: TapsihanApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Add Longsilog (₱90)
      await tester.tap(find.text('Longsilog').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Open Payment sheet and switch to GCash
      await tester.tap(find.text('Complete Order'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('GCash'));
      await tester.pumpAndSettle();

      // Number pad is hidden; GCash instruction and Show QR are visible
      expect(find.text('Exact Amount'), findsNothing);
      expect(find.text('Show GCash QR'), findsOneWidget);
      expect(
        find.text(
          'Check that ₱90 arrived in the GCash app, then tap Confirm.',
        ),
        findsOneWidget,
      );

      // Enter optional last 4 digits
      await tester.enterText(find.byType(TextField), '9876');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm GCash Payment'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Verify Summary Today split:
      // Initial today: Cash 435 (150 + 285), GCash 215
      // After GCash ₱90: Cash 435, GCash 305, Total Sales 740, 4 orders
      await tester.tap(find.text('Summary'));
      await tester.pumpAndSettle();

      expect(find.text('4 orders'), findsOneWidget);
      expect(find.text('₱740'), findsNWidgets(2)); // Sales & Profit (cost = ₱0)
      expect(find.text('₱435'), findsOneWidget);
      expect(find.text('₱305'), findsOneWidget);

      // Check Past Orders displays GCash tag + Ref #9876
      await tester.tap(find.text('View All Orders'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Today:'));
      await tester.pumpAndSettle();

      expect(find.text('Ref #9876'), findsOneWidget);
      expect(find.text('Edit Order'), findsNWidgets(4));
    },
  );

  testWidgets(
    'Editing today order adds item with balance due, keeps order count, updates inventory delta, and records history',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: TapsihanApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Open Past Orders -> Today
      await tester.tap(find.text('Past Orders'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Today:'));
      await tester.pumpAndSettle();

      // Verify Order #101 (mock edited order) shows Edited badge & #102 shows Ref #4829
      expect(find.text('Edited'), findsOneWidget);
      expect(find.text('Ref #4829'), findsOneWidget);

      // Tap Edit Order on the first tile (Order #103, initially ₱150)
      await tester.tap(find.text('Edit Order').first);
      await tester.pumpAndSettle();

      // Header shows Editing Order #103
      expect(find.text('Editing Order #103'), findsWidgets);

      // Filter to Extras and add Extra Egg (₱25)
      await tester.tap(find.text('Extras'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Extra Egg').first);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('New'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Balance due: ₱25'), findsOneWidget);

      // Save Changes opens PaymentSheet for ONLY ₱25
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Balance due: ₱25'), findsWidgets);
      await tester.tap(find.text('GCash'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '2468');
      await tester.tap(find.text('Confirm GCash Payment'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Still 3 orders for Today!
      expect(find.text('Today (3 orders)'), findsOneWidget);
      // Updated total for Order #103: 150 + 25 = ₱175
      expect(find.text('₱175'), findsOneWidget);

      // Open Order Details dialog to verify History section
      await tester.tap(find.textContaining('Order #103'));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
      expect(find.textContaining('Added Extra Egg ×1'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Remove Extra Egg (₱25) from Order #103 -> triggers Refund due: ₱25
      await tester.tap(find.text('Edit Order').first);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.descendant(
          of: find.byType(ListView).last,
          matching: find.text('Extra Egg'),
        ),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Remove').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove').last);
      await tester.pumpAndSettle();
      expect(find.text('Refund due: ₱25'), findsOneWidget);
      await tester.tap(find.text('Confirm Refund'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GCash'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Refund').last);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Order count still 3; Order #103 total updated back to ₱150 (175 - 25)
      expect(find.text('Today (3 orders)'), findsOneWidget);
      expect(find.text('₱150'), findsOneWidget);

      // Go back to days list -> Yesterday is view-only
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Yesterday:'));
      await tester.pumpAndSettle();
      expect(find.text("Can't edit past days."), findsWidgets);
      expect(find.text('Edit Order'), findsNothing);
    },
  );
}
