import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../backend/backend.dart';
import '../backend/sync_controller.dart' show backendProvider;
import '../data/providers.dart';

/// The AI coach (weekly assessment and chat) is one auto-renewing monthly
/// subscription. Create a product with this ID in App Store Connect and in
/// Google Play Console, priced at US$7.99 a month.
const aiSubscriptionId = 'bonnifit_ai_monthly_v2';

/// Shown until the store answers (and if it can't), so the paywall always
/// states the price. The store's own localized price wins when it has one.
const aiSubscriptionFallbackPrice = r'$7.99';

/// A purchase as the store reports it, reduced to what the app needs.
class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.status,
    required this.verificationData,
    this.error,
    this.raw,
  });
  final String productId;
  final PurchaseStatus status;

  /// iOS: the signed StoreKit 2 transaction (JWS). Android: the purchase token.
  final String verificationData;
  final String? error;

  /// The plugin's own object, needed to finish the transaction.
  final Object? raw;
}

/// The app store, behind an interface so tests can use a fake.
abstract class StoreGateway {
  Stream<List<StorePurchase>> get purchases;
  Future<bool> isAvailable();

  /// The localized price ("$7.99", "€8,99" …), or null if the store has no
  /// such product (not set up yet, or no store on this device).
  Future<String?> price();
  Future<void> buy();
  Future<void> restore();
  Future<void> finish(StorePurchase p);
  String get platform; // 'ios' or 'android'
}

class InAppPurchaseGateway implements StoreGateway {
  final _iap = InAppPurchase.instance;
  ProductDetails? _product;

  @override
  String get platform => Platform.isIOS ? 'ios' : 'android';

  @override
  Stream<List<StorePurchase>> get purchases => _iap.purchaseStream.map(
    (list) => [
      for (final p in list)
        StorePurchase(
          productId: p.productID,
          status: p.status,
          verificationData: p.verificationData.serverVerificationData,
          error: p.error?.message,
          raw: p,
        ),
    ],
  );

  @override
  Future<bool> isAvailable() => _iap.isAvailable();

  Future<ProductDetails?> _load() async {
    if (_product != null) return _product;
    if (!await _iap.isAvailable()) return null;
    final r = await _iap.queryProductDetails({aiSubscriptionId});
    return _product = r.productDetails.where((p) => p.id == aiSubscriptionId).firstOrNull;
  }

  @override
  Future<String?> price() async => (await _load())?.price;

  @override
  Future<void> buy() async {
    final product = await _load();
    if (product == null) throw const BackendException('The subscription is not available in the store yet.');
    // Subscriptions are bought as non-consumables with this plugin.
    await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<void> finish(StorePurchase p) async {
    final raw = p.raw;
    if (raw is PurchaseDetails && raw.pendingCompletePurchase) await _iap.completePurchase(raw);
  }
}

final storeGatewayProvider = Provider<StoreGateway>((ref) => InAppPurchaseGateway());

class SubscriptionState {
  const SubscriptionState({this.price, this.busy = false, this.error, this.message, this.store});
  final String? price;
  final bool busy;
  final String? error;
  final String? message;

  /// Where the account's active subscription was bought, as the server
  /// reports it: 'apple', 'google', or null (none, or not known yet).
  final String? store;

  String get displayPrice => price ?? aiSubscriptionFallbackPrice;
}

/// Buys, restores and verifies the AI subscription. Every purchase is checked
/// by the server with Apple or Google before premium is switched on; the
/// server is the only one that can set it.
class SubscriptionController extends Notifier<SubscriptionState> {
  StreamSubscription<List<StorePurchase>>? _sub;

  @override
  SubscriptionState build() {
    try {
      _sub = ref.read(storeGatewayProvider).purchases.listen(_onPurchases, onError: (_) {});
    } catch (_) {
      // No store on this device (or in tests).
    }
    ref.onDispose(() => _sub?.cancel());
    _loadPrice();
    return const SubscriptionState();
  }

  Future<void> _loadPrice() async {
    try {
      final p = await ref.read(storeGatewayProvider).price();
      if (p != null) state = SubscriptionState(price: p, busy: state.busy, error: state.error, store: state.store);
    } catch (_) {}
  }

  SubscriptionState _with({bool? busy, String? error, String? message}) => SubscriptionState(
    price: state.price,
    busy: busy ?? state.busy,
    error: error,
    message: message,
    store: state.store,
  );

  Future<void> buy() async {
    state = _with(busy: true);
    try {
      await ref.read(storeGatewayProvider).buy();
      // The result arrives on the purchase stream.
    } on BackendException catch (e) {
      state = _with(busy: false, error: e.message);
    } catch (e) {
      state = _with(busy: false, error: 'The store could not start the purchase.');
    }
  }

  Future<void> restore() async {
    state = _with(busy: true);
    try {
      await ref.read(storeGatewayProvider).restore();
      // Restored purchases arrive on the stream; nothing there means none.
      await Future<void>.delayed(const Duration(seconds: 4));
      if (state.busy) state = _with(busy: false, message: 'No active subscription found for this store account.');
    } catch (_) {
      state = _with(busy: false, error: 'Could not reach the store.');
    }
  }

  /// Asks the server for the current status (renewal or expiry) and updates
  /// the phone. The server knows every subscription of the account, from
  /// either store, so a purchase made on another phone counts too. Quiet:
  /// used at start-up and after signing in.
  Future<void> refresh() async {
    final backend = ref.read(backendProvider);
    if (backend.currentUser == null) return;
    try {
      final r = await backend.callFunction('verify-purchase', {'refresh': true});
      _apply(r);
    } catch (e) {
      debugPrint('Subscription refresh failed: $e');
    }
  }

  Future<void> _onPurchases(List<StorePurchase> list) async {
    final store = ref.read(storeGatewayProvider);
    for (final p in list) {
      if (p.productId != aiSubscriptionId) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          state = _with(busy: true);
        case PurchaseStatus.canceled:
          state = _with(busy: false);
          await store.finish(p);
        case PurchaseStatus.error:
          state = _with(busy: false, error: p.error ?? 'The purchase did not go through.');
          await store.finish(p);
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          try {
            final r = await ref.read(backendProvider).callFunction('verify-purchase', {
              'platform': store.platform,
              'productId': p.productId,
              'verificationData': p.verificationData,
            });
            final active = _apply(r);
            // Finish only once the server has it, so nothing paid is lost.
            await store.finish(p);
            state = _with(
              busy: false,
              message: active ? 'Your AI subscription is active.' : 'This subscription has expired.',
            );
          } on BackendException catch (e) {
            state = _with(busy: false, error: e.message);
          } catch (_) {
            state = _with(busy: false, error: 'Could not confirm the purchase. Try "Restore purchases" later.');
          }
      }
    }
  }

  bool _apply(Map<String, dynamic> r) {
    final active = r['premium'] == true;
    ref.read(accountProvider.notifier).setPremium(active);
    final store = r['store'];
    state = SubscriptionState(
      price: state.price,
      busy: state.busy,
      error: state.error,
      message: state.message,
      store: active && (store == 'apple' || store == 'google') ? store as String : null,
    );
    return active;
  }
}

final subscriptionProvider = NotifierProvider<SubscriptionController, SubscriptionState>(SubscriptionController.new);
