import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../core/config.dart';
import '../models/player_data.dart';
import 'telemetry_service.dart';

/// In-App Purchase yönetimi — coin/gem/bundle/remove-ads/VIP/battle-pass.
class IapService {
  IapService({required this.playerData});

  final PlayerData playerData;
  final InAppPurchase _iap = InAppPurchase.instance;

  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool _available = false;
  List<ProductDetails> _products = [];

  bool get isAvailable => _available;
  List<ProductDetails> get products => _products;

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
    TelemetryService.instance.purchase(id);

    if (AppConfig.coinPackages.containsKey(id)) {
      final amount = AppConfig.coinPackages[id]!;
      await playerData.addCoins(amount);
      purchaseMessage.value = '$amount coin hesabına eklendi! 🎉';
    } else if (AppConfig.gemPackages.containsKey(id)) {
      final amount = AppConfig.gemPackages[id]!;
      await playerData.addGems(amount);
      purchaseMessage.value = '$amount elmas hesabına eklendi! 💎';
    } else if (AppConfig.bundlePackages.containsKey(id)) {
      final pkg = AppConfig.bundlePackages[id]!;
      final coins = pkg['coins'] as int? ?? 0;
      final gems = pkg['gems'] as int? ?? 0;
      final items = (pkg['items'] as List?)?.cast<String>() ?? const <String>[];
      if (coins > 0) await playerData.addCoins(coins);
      if (gems > 0) await playerData.addGems(gems);
      for (final item in items) {
        if (item.startsWith('skin_')) {
          await playerData.ownSkin(item.replaceFirst('skin_', ''));
        } else if (item.startsWith('theme_')) {
          await playerData.ownTheme(item.replaceFirst('theme_', ''));
        } else if (item.startsWith('avatar_')) {
          await playerData.ownAvatar(item);
        } else if (item.startsWith('char_')) {
          await playerData.ownCharacter(item);
        } else if (item == 'battle_pass_premium') {
          await playerData.setBattlePassPremium(true);
        }
      }
      purchaseMessage.value = 'Paket alındı! 🎁';
    } else if (id == AppConfig.iapRemoveAds) {
      await playerData.setRemoveAdsPurchased(true);
      purchaseMessage.value = 'Reklamlar kaldırıldı! 🚫📱';
    } else if (id == AppConfig.iapPremiumThemes) {
      await playerData.setPremiumThemesPurchased(true);
      purchaseMessage.value = 'Premium temalar açıldı! 🎨';
    } else if (id == AppConfig.iapBundleAllSkins) {
      // Tüm skin'leri ver
      // Catalog'a erişim circular import — burada user data'da işaretle.
      await playerData.ownSkin('all_unlocked');
      purchaseMessage.value = 'Tüm skinler açıldı! 🌈';
    } else if (id == AppConfig.iapVip) {
      await playerData.setVipMember(true);
      await playerData.addCoins(2000);
      await playerData.addGems(150);
      purchaseMessage.value = 'VIP üyelik aktif! 👑';
    }
    await playerData.unlockAchievement('first_purchase');
  }

  void dispose() {
    _sub?.cancel();
    purchaseMessage.dispose();
    isPurchasing.dispose();
  }
}
