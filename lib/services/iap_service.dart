import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../core/config.dart';
import '../models/player_data.dart';

/// In-App Purchase yönetimi.
class IapService {
  IapService({required this.playerData});

  final PlayerData playerData;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool _available = false;
  List<ProductDetails> _products = [];

  bool get isAvailable => _available;
  List<ProductDetails> get products => _products;

  /// Satın alma sonucu UI'ye iletmek için
  final ValueNotifier<String?> purchaseMessage = ValueNotifier(null);
  final ValueNotifier<bool> isPurchasing = ValueNotifier(false);

  Future<void> init() async {
    _available = await _iap.isAvailable();
    if (!_available) {
      debugPrint('[IAP] Store unavailable on this device.');
      return;
    }

    _sub = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _sub?.cancel(),
      onError: (Object e) => debugPrint('[IAP] stream error: $e'),
    );

    await loadProducts();
    // Önceden satın alınanları geri yükle (özellikle iOS için zorunlu)
    unawaited(restorePurchases());
  }

  Future<void> loadProducts() async {
    try {
      final response = await _iap.queryProductDetails(AppConfig.allProductIds);
      if (response.error != null) {
        debugPrint('[IAP] queryProducts error: ${response.error}');
      }
      _products = response.productDetails;
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint('[IAP] not found: ${response.notFoundIDs}');
      }
    } catch (e) {
      debugPrint('[IAP] loadProducts exception: $e');
    }
  }

  ProductDetails? findProduct(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> buy(String productId) async {
    if (!_available) {
      purchaseMessage.value = 'Mağaza şu an kullanılamıyor.';
      return false;
    }
    final product = findProduct(productId);
    if (product == null) {
      purchaseMessage.value = 'Ürün bulunamadı: $productId';
      return false;
    }
    isPurchasing.value = true;
    final param = PurchaseParam(productDetails: product);
    try {
      if (AppConfig.consumableIds.contains(productId)) {
        return await _iap.buyConsumable(purchaseParam: param);
      } else {
        return await _iap.buyNonConsumable(purchaseParam: param);
      }
    } catch (e) {
      isPurchasing.value = false;
      purchaseMessage.value = 'Satın alma hatası: $e';
      return false;
    }
  }

  Future<void> restorePurchases() async {
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('[IAP] restore error: $e');
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          isPurchasing.value = true;
          break;
        case PurchaseStatus.error:
          isPurchasing.value = false;
          purchaseMessage.value = 'Satın alma başarısız: ${p.error?.message ?? ''}';
          break;
        case PurchaseStatus.canceled:
          isPurchasing.value = false;
          purchaseMessage.value = 'Satın alma iptal edildi.';
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _grant(p);
          isPurchasing.value = false;
          break;
      }
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
  }

  Future<void> _grant(PurchaseDetails p) async {
    final id = p.productID;
    if (AppConfig.coinPackages.containsKey(id)) {
      final amount = AppConfig.coinPackages[id]!;
      await playerData.addCoins(amount);
      purchaseMessage.value = '$amount coin hesabına eklendi! 🎉';
    } else if (id == AppConfig.iapRemoveAds) {
      await playerData.setRemoveAdsPurchased(true);
      purchaseMessage.value = 'Reklamlar kaldırıldı! 🎉';
    } else if (id == AppConfig.iapPremiumThemes) {
      await playerData.setPremiumThemesPurchased(true);
      purchaseMessage.value = 'Premium temalar kilidi açıldı! 🎨';
    }
    await playerData.unlockAchievement('first_purchase');
  }

  void dispose() {
    _sub?.cancel();
    purchaseMessage.dispose();
    isPurchasing.dispose();
  }
}
