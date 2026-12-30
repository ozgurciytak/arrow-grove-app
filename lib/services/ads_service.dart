import '../data/monetization_config.dart';

/// Reklam türleri
enum AdType { interstitial, rewarded }

/// Ödüllü reklam ödül türleri
enum RewardType { extraLife, freeUndo, freeHint }

/// Soyut reklam arayüzü – gerçek SDK sonra takılır.
abstract class IAdsService {
  /// Geçiş reklamı gösterilmeli mi?
  bool shouldShowInterstitial({
    required int levelNumber,
    required bool justLost,
  });

  /// Geçiş reklamını göster
  Future<bool> showInterstitial();

  /// Ödüllü reklam hazır mı?
  bool isRewardedReady();

  /// Ödüllü reklam göster, ödül türünü belirle
  Future<bool> showRewarded(RewardType rewardType);

  /// Bugün gösterilen geçiş reklamı sayısı
  int get todayInterstitialCount;

  /// Reklamsız satın alım yapılmış mı?
  bool get isAdFree;
  set isAdFree(bool value);
}

/// Sahte (Fake) reklam servisi – geliştirme ve test için.
/// Gerçek reklam göstermez, tüm kuralları simüle eder.
class FakeAdsService implements IAdsService {
  FakeAdsService();

  int _interstitialCount = 0;
  int _lastResetDay = -1;
  int _levelsSinceLastAd = 0;
  bool _adFree = false;

  /// Test için: her zaman başarılı mı, yoksa simüle edilmiş hata mı?
  bool simulateAdFailure = false;

  @override
  bool get isAdFree => _adFree;

  @override
  set isAdFree(bool value) => _adFree = value;

  @override
  int get todayInterstitialCount => _interstitialCount;

  void _resetDailyCounterIfNeeded() {
    final today = DateTime.now().day;
    if (today != _lastResetDay) {
      _interstitialCount = 0;
      _lastResetDay = today;
    }
  }

  @override
  bool shouldShowInterstitial({
    required int levelNumber,
    required bool justLost,
  }) {
    // Reklamsız satın alım varsa gösterme
    if (_adFree) return false;

    // Kaybedilen seviye sonrası gösterme (oyuncu zaten sinirli)
    if (justLost) return false;

    // Eşik seviyesinin altındaysa gösterme
    if (levelNumber <= MonetizationConfig.startLevelForInterstitials) {
      return false;
    }

    _resetDailyCounterIfNeeded();

    // Günlük limit aşıldıysa gösterme
    if (_interstitialCount >= MonetizationConfig.maxInterstitialsPerDay) {
      return false;
    }

    // Aralık kontrolü
    _levelsSinceLastAd++;
    if (_levelsSinceLastAd < MonetizationConfig.interstitialInterval) {
      return false;
    }

    return true;
  }

  @override
  Future<bool> showInterstitial() async {
    if (simulateAdFailure) return false;

    _resetDailyCounterIfNeeded();
    _interstitialCount++;
    _levelsSinceLastAd = 0;

    // Sahte: 200ms bekle (gerçek SDK'da reklam yükleme süresi)
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return true;
  }

  @override
  bool isRewardedReady() {
    // Sahte serviste her zaman hazır (simüle edilmiş hata hariç)
    return !simulateAdFailure;
  }

  @override
  Future<bool> showRewarded(RewardType rewardType) async {
    if (simulateAdFailure) return false;

    // Sahte: 300ms bekle
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return true;
  }

  /// Test amaçlı: sayaçları sıfırla
  void resetCounters() {
    _interstitialCount = 0;
    _levelsSinceLastAd = 0;
    _lastResetDay = -1;
  }
}
