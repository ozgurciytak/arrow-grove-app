class MonetizationConfig {
  /// Gerçek reklam SDK'sı bağlanıp Ad Unit ID'ler girildiğinde true yapılmalıdır.
  /// İlk mağaza sürümü sahte reklam göstermemek için false olarak gelir.
  static const bool adsEnabled = false;

  /// Reklam kapalıyken tohum ile +1 can alma bedeli
  static const int extraLifeSeedCost = 5;

  /// Geçiş reklamlarının gösterilmeye başlanacağı seviye eşiği (6. seviyeden sonra)
  static const int startLevelForInterstitials = 6;

  /// Seviye aralığı (her 3 seviyede bir)
  static const int interstitialInterval = 3;

  /// Günlük maksimum geçiş reklamı gösterim sınırı
  static const int maxInterstitialsPerDay = 8;

  /// Reklamsız paket ürün kimliği
  static const String removeAdsProductId = 'arrow_grove_remove_ads';

  /// Başlangıç paketi ürün kimliği
  static const String starterPackProductId = 'arrow_grove_starter_pack';

  /// Başlangıç paketinin verdiği tohum miktarı
  static const int starterPackSeeds = 50;
}
