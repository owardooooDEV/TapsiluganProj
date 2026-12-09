import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapsihan_pos/app.dart';

void main() {
  testWidgets(
    'Completing a Tapsilog order deducts inventory and updates summary',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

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

      // Let the 2-second feedback SnackBar dismiss before tapping Complete Order
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // 2. Complete order with ₱100 bill -> ₱5 change
      await tester.tap(find.text('Complete Order'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('₱100'));
      await tester.pumpAndSettle();
      expect(find.text('₱5'), findsOneWidget);

      await tester.tap(find.text('Confirm & Save'));
      await tester.pumpAndSettle();

      // Cart resets after completion
      expect(find.text('0 items'), findsOneWidget);

      // 3. Switch to Inventory tab and verify Tapsilog ingredients deducted
      // Initial: Beef Tapa 24 -> 23 servings, Itlog 36 -> 35 pcs
      await tester.tap(find.text('Inventory'));
      await tester.pumpAndSettle();

      expect(find.text('23 servings'), findsOneWidget);
      expect(find.text('35 pcs'), findsOneWidget);

      // 4. Switch to Summary tab and verify Today's orders count increased (3 -> 4)
      await tester.tap(find.text('Summary'));
      await tester.pumpAndSettle();

      expect(find.text('4 orders'), findsOneWidget);
    },
  );
}
