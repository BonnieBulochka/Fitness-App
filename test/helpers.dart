import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// First launch: read both documents to the end, accept them and agree to
/// the processing of personal and health data.
Future<void> passTermsGate(WidgetTester tester) async {
  await tester.pumpAndSettle();
  for (final doc in ['gateTerms', 'gatePrivacy']) {
    await tester.tap(find.byKey(Key(doc)));
    await tester.pumpAndSettle();
    for (var i = 0; i < 300 && find.byKey(const Key('acceptDocument')).evaluate().isEmpty; i++) {
      await tester.tap(find.byKey(const Key('scrollDocument')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('acceptDocument')));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(find.byKey(const Key('acceptDataProcessing')));
  await tester.tap(find.byKey(const Key('acceptDataProcessing')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('acceptTermsGate')));
  await tester.pumpAndSettle();
}

/// The nutrition safety screening: not pregnant, no eating disorder
/// history, no medical conditions (or the given answers).
Future<void> answerSafetyScreening(WidgetTester tester, {bool ed = false, bool conditions = false}) async {
  final preg = find.byKey(const Key('preg_Pregnancy.no'));
  if (preg.evaluate().isNotEmpty) {
    await tester.ensureVisible(preg);
    await tester.tap(preg);
    await tester.pump();
  }
  final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  for (final (key, yes) in [('edHistory', ed), ('hasConditions', conditions)]) {
    await tester.scrollUntilVisible(find.byKey(Key(key)), 120, scrollable: list.last);
    final f = find.descendant(of: find.byKey(Key(key)), matching: find.text(yes ? 'Yes' : 'No'));
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pump();
  }
}
