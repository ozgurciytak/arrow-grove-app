import '../data/monetization_config.dart';

/// Satın alma ürün durumu
enum PurchaseState { notPurchased, pending, purchased, failed }

/// Soyut satın alma arayüzü – gerçek SDK sonra takılır.
abstract class IIapService {
  /// Ürün fiyatlarını yükle
  Future<void> initialize();

  /// Reklamsız paket satın alındı mı?
  bool get isAdFreePurchased;

  /// Başlangıç paketi satın alındı mı?
  bool get isStarterPackPurchased;

  /// Reklamsız paket satın al
  Future<PurchaseState> purchaseRemoveAds();

  /// Başlangıç paketi satın al
  Future<PurchaseState> purchaseStarterPack();

  /// Önceki satın alımları geri yükle
  Future<void> restorePurchases();

  /// Ürün fiyat metni (store'dan alınır)
  String getPriceText(String productId);
}

/// Sahte (Fake) satın alma servisi – geliştirme ve test için.
class FakeIapService implements IIapService {
  bool _adFreePurchased = false;
  bool _starterPackPurchased = false;

  /// Test için: satın alma başarısız mı simüle edilsin?
  bool simulatePurchaseFailure = false;

  @override
  Future<void> initialize() async {
    // Sahte: hemen hazır
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  @override
  bool get isAdFreePurchased => _adFreePurchased;

  @override
  bool get isStarterPackPurchased => _starterPackPurchased;

  @override
  Future<PurchaseState> purchaseRemoveAds() async {
    if (simulatePurchaseFailure) return PurchaseState.failed;

    await Future<void>.delayed(const Duration(milliseconds: 200));
    _adFreePurchased = true;
    return PurchaseState.purchased;
  }

  @override
  Future<PurchaseState> purchaseStarterPack() async {
    if (simulatePurchaseFailure) return PurchaseState.failed;

    await Future<void>.delayed(const Duration(milliseconds: 200));
    _starterPackPurchased = true;
    return PurchaseState.purchased;
  }

  @override
  Future<void> restorePurchases() async {
    // Sahte: hiçbir şey yapma
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  @override
  String getPriceText(String productId) {
    if (productId == MonetizationConfig.removeAdsProductId) {
      return '\$2.99'; // Sahte fiyat
    }
    if (productId == MonetizationConfig.starterPackProductId) {
      return '\$0.99'; // Sahte fiyat
    }
    return '—';
  }
}
