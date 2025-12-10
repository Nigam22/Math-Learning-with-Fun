import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing in-app purchases (Remove Ads)
class PurchaseService {
  static const String removeAdsProductId = 'remove_ads';
  static const String _isAdRemovedKey = 'is_ad_removed';

  static final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  static List<ProductDetails> _products = [];
  static bool _isAvailable = false;

  /// Initialize in-app purchases
  static Future<void> initialize() async {
    _isAvailable = await _inAppPurchase.isAvailable();
    if (_isAvailable) {
      await _loadProducts();
    }
  }

  /// Load available products
  static Future<void> _loadProducts() async {
    try {
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails({removeAdsProductId});

      if (response.error == null) {
        _products = response.productDetails;
      } else {
        print('Error loading products: ${response.error}');
      }
    } catch (e) {
      print('Error in _loadProducts: $e');
    }
  }

  /// Get Remove Ads product details
  static ProductDetails? getRemoveAdsProduct() {
    if (_products.isEmpty) return null;
    return _products.firstWhere(
      (p) => p.id == removeAdsProductId,
      orElse: () => _products.first,
    );
  }

  /// Purchase Remove Ads
  static Future<bool> purchaseRemoveAds() async {
    try {
      final product = getRemoveAdsProduct();
      if (product == null) {
        print('Remove Ads product not found');
        return false;
      }

      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
      );

      await _inAppPurchase.buyNonConsumable(
        purchaseParam: purchaseParam,
      );

      return true;
    } catch (e) {
      print('Error purchasing Remove Ads: $e');
      return false;
    }
  }

  /// Check if ads have been removed
  static Future<bool> isAdRemoved() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isAdRemovedKey) ?? false;
  }

  /// Mark ads as removed (called after successful purchase)
  static Future<void> setAdRemoved(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isAdRemovedKey, value);
  }

  /// Restore purchases (for users switching devices or reinstalling)
  static Future<void> restorePurchases() async {
    try {
      await _inAppPurchase.restorePurchases();
    } catch (e) {
      print('Error restoring purchases: $e');
    }
  }

  /// Get all past purchases (stub - purchases are checked via stream)
  static Future<List<PurchaseDetails>> getPastPurchases() async {
    // Note: Use purchaseStream to monitor purchases instead
    return [];
  }

  /// Listen to purchase updates
  static Stream<List<PurchaseDetails>> get purchaseUpdates =>
      _inAppPurchase.purchaseStream;

  /// Check if service is available
  static bool isServiceAvailable() => _isAvailable;
}
