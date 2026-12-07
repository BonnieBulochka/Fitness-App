import 'dart:async';

import 'package:fitness_app/backend/backend.dart';
import 'package:fitness_app/backend/sync_controller.dart';
import 'package:fitness_app/data/local_store.dart';
import 'package:fitness_app/data/providers.dart';
import 'package:fitness_app/screens/settings/settings_screen.dart';
import 'package:fitness_app/services/subscription.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show PurchaseStatus;
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test.dart' show FakeBackend;

class FakeStore implements StoreGateway {
  FakeStore({this.storePrice});
  final String? storePrice;
  final _controller = StreamController<List<StorePurchase>>.broadcast();
  final finished = <StorePurchase>[];
  int buys = 0;

  void emit(List<StorePurchase> p) => _controller.add(p);

  @override
  Stream<List<StorePurchase>> get purchases => _controller.stream;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> price() async => storePrice;
  @override
  Future<void> buy() async => buys++;
  @override
  Future<void> restore() async {}
  @override
  Future<void> finish(StorePurchase p) async => finished.add(p);
  @override
  String get platform => 'ios';
}

const _bought = StorePurchase(
  productId: aiSubscriptionId,
  status: PurchaseStatus.purchased,
  verificationData: 'signed-transaction',
);

void main() {
  Future<(ProviderContainer, FakeBackend, FakeStore)> setup({String? price}) async {
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    final backend = FakeBackend();
    final fakeStore = FakeStore(storePrice: price);
    final c = ProviderContainer(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        backendProvider.overrideWithValue(backend),
        storeGatewayProvider.overrideWithValue(fakeStore),
      ],
    );
    addTearDown(c.dispose);
    c.read(accountProvider.notifier).adoptSignedIn(email: 'kate@example.com', name: 'Kate');
    return (c, backend, fakeStore);
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('price: \$7.99 until the store answers, then the store\'s own price', () async {
    final (c, _, _) = await setup();
    expect(c.read(subscriptionProvider).displayPrice, r'$7.99');
    final (c2, _, _) = await setup(price: '€8,99');
    c2.read(subscriptionProvider);
    await settle();
    expect(c2.read(subscriptionProvider).displayPrice, '€8,99');
  });

  test('a purchase is checked by the server before premium turns on', () async {
    final (c, backend, store) = await setup();
    backend.functions['verify-purchase'] = (_) => {'premium': true, 'expiresAt': '2027-01-06T00:00:00Z'};
    await c.read(subscriptionProvider.notifier).buy();
    expect(store.buys, 1);
    expect(c.read(accountProvider).premium, isFalse);

    store.emit([_bought]);
    await settle();
    final (name, body) = backend.calls.single;
    expect(name, 'verify-purchase');
    expect(body, {'platform': 'ios', 'productId': aiSubscriptionId, 'verificationData': 'signed-transaction'});
    expect(c.read(accountProvider).premium, isTrue);
    expect(store.finished, hasLength(1));
    expect(c.read(subscriptionProvider).busy, isFalse);
  });

  test('a purchase the server rejects does not unlock and is not finished', () async {
    final (c, backend, store) = await setup();
    backend.functions['verify-purchase'] = (_) =>
        throw const BackendException('The transaction is not signed by Apple.');
    c.read(subscriptionProvider); // listening, as at app start
    store.emit([_bought]);
    await settle();
    expect(c.read(accountProvider).premium, isFalse);
    expect(store.finished, isEmpty);
    expect(c.read(subscriptionProvider).error, contains('not signed by Apple'));
  });

  test('refresh turns premium off once the subscription has expired', () async {
    final (c, backend, _) = await setup();
    c.read(accountProvider.notifier).setPremium(true);
    backend.functions['verify-purchase'] = (body) {
      expect(body, {'refresh': true});
      return {'premium': false, 'expiresAt': '2026-11-01T00:00:00Z'};
    };
    await c.read(subscriptionProvider.notifier).refresh();
    expect(c.read(accountProvider).premium, isFalse);
  });

  test('refresh keeps premium when the server cannot be reached', () async {
    final (c, _, _) = await setup();
    c.read(accountProvider.notifier).setPremium(true);
    await c.read(subscriptionProvider.notifier).refresh(); // not set up → error
    expect(c.read(accountProvider).premium, isTrue);
  });

  test('the server says where the subscription was bought, from either store', () async {
    final (c, backend, _) = await setup();
    backend.functions['verify-purchase'] = (_) => {
      'premium': true,
      'expiresAt': '2027-01-06T00:00:00Z',
      'store': 'google',
    };
    await c.read(subscriptionProvider.notifier).refresh();
    expect(c.read(accountProvider).premium, isTrue);
    expect(c.read(subscriptionProvider).store, 'google');
    backend.functions['verify-purchase'] = (_) => {'premium': false, 'expiresAt': null, 'store': null};
    await c.read(subscriptionProvider.notifier).refresh();
    expect(c.read(subscriptionProvider).store, isNull);
  });

  testWidgets('a subscription bought on the other kind of phone says where to manage it', (tester) async {
    final (c, backend, _) = await tester.runAsync(() => setup()) ?? (throw StateError('setup'));
    backend.functions['verify-purchase'] = (_) => {
      'premium': true,
      'expiresAt': '2027-01-06T00:00:00Z',
      'store': 'apple',
    };
    await tester.runAsync(() => c.read(subscriptionProvider.notifier).refresh());
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: Scaffold(body: SubscriptionTile())),
      ),
    );
    // Tests run as a non-iOS platform: an App Store purchase is "elsewhere".
    expect(find.text('Active · bought in the App Store'), findsOneWidget);
    await tester.tap(find.byKey(const Key('manageSubscription')));
    await tester.pumpAndSettle();
    expect(find.text('Bought in the App Store'), findsOneWidget);
  });
}
