import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapsihan_pos/app.dart';

void main() {
  testWidgets('POS screen adds Tapsilog to current order', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: TapsihanApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Tapsilog'), findsOneWidget);
    expect(find.text('₱95'), findsOneWidget);

    await tester.tap(find.text('Tapsilog'));
    await tester.pump();

    expect(find.text('×1'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
  });
}
