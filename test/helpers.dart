import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// First launch: read both documents to the end and accept them.
Future<void> passTermsGate(WidgetTester tester) async {
  await tester.pumpAndSettle();
  for (final doc in ['gateTerms', 'gatePrivacy']) {
    await tester.tap(find.byKey(Key(doc)));
    await tester.pumpAndSettle();
    for (var i = 0; i < 30 && find.byKey(const Key('acceptDocument')).evaluate().isEmpty; i++) {
      await tester.tap(find.byKey(const Key('scrollDocument')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('acceptDocument')));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byKey(const Key('acceptTermsGate')));
  await tester.pumpAndSettle();
}
