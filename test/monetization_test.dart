import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arrow_grove/services/ads_service.dart';
import 'package:arrow_grove/services/iap_service.dart';
import 'package:arrow_grove/services/save_service.dart';

void main() {
  group('FakeAdsService', () {
    late FakeAdsService ads;

    setUp(() {
      ads = FakeAdsService();
    });

    test('Eşik altındaki seviyelerde geçiş reklamı gösterilmez', () {
      for (int level = 1; level <= 6; level++) {
        expect(
          ads.shouldShowInterstitial(levelNumber: level, justLost: false),
          isFalse,
          reason: 'Seviye $level eşiğin altında/eşit, reklam gösterilmemeli',
        );
      }
    });

    test('Eşik üzerinde ve aralık dolduysa reklam gösterilir', () {
      // İlk çağrıda levelsSinceLastAd = 1, aralık = 3, gösterilmez
      expect(
        ads.shouldShowInterstitial(levelNumber: 7, justLost: false),
        isFalse,
      );
      // İkinci çağrı: levelsSinceLastAd = 2, hâlâ gösterilmez
      expect(
        ads.shouldShowInterstitial(levelNumber: 8, justLost: false),
        isFalse,
      );
      // Üçüncü çağrı: levelsSinceLastAd = 3, şimdi gösterilir
      expect(
        ads.shouldShowInterstitial(levelNumber: 9, justLost: false),
        isTrue,
      );
    });

    test('Kaybedilen seviye sonrası reklam gösterilmez', () {
      // Aralığı doldur
      ads.shouldShowInterstitial(levelNumber: 10, justLost: false);
      ads.shouldShowInterstitial(levelNumber: 11, justLost: false);

      // Normalde gösterilecekti ama kayıp sonrası gösterilmez
      expect(
        ads.shouldShowInterstitial(levelNumber: 12, justLost: true),
        isFalse,
      );
    });

    test('Ad-free satın alım tüm reklamları engeller', () {
      ads.isAdFree = true;

      // Aralığı doldur
      ads.shouldShowInterstitial(levelNumber: 100, justLost: false);
      ads.shouldShowInterstitial(levelNumber: 101, justLost: false);

      expect(
        ads.shouldShowInterstitial(levelNumber: 102, justLost: false),
        isFalse,
      );
    });

    test('Günlük limit aşılınca reklam gösterilmez', () async {
      // 8 reklam göster (günlük limit)
      for (int i = 0; i < 8; i++) {
        await ads.showInterstitial();
      }

      // Aralığı doldurarak sorgula
      ads.shouldShowInterstitial(levelNumber: 100, justLost: false);
      ads.shouldShowInterstitial(levelNumber: 101, justLost: false);

      expect(
        ads.shouldShowInterstitial(levelNumber: 102, justLost: false),
        isFalse,
        reason: 'Günlük limit (8) aşıldı',
      );
      expect(ads.todayInterstitialCount, equals(8));
    });

    test('Simüle edilmiş hata durumunda reklam başarısız döner', () async {
      ads.simulateAdFailure = true;
      expect(await ads.showInterstitial(), isFalse);
      expect(await ads.showRewarded(RewardType.extraLife), isFalse);
      expect(ads.isRewardedReady(), isFalse);
    });

    test('Ödüllü reklam başarıyla gösterilir', () async {
      expect(ads.isRewardedReady(), isTrue);
      expect(await ads.showRewarded(RewardType.extraLife), isTrue);
      expect(await ads.showRewarded(RewardType.freeUndo), isTrue);
      expect(await ads.showRewarded(RewardType.freeHint), isTrue);
    });

    test('showInterstitial sayacı artırır', () async {
      expect(ads.todayInterstitialCount, equals(0));
      await ads.showInterstitial();
      expect(ads.todayInterstitialCount, equals(1));
      await ads.showInterstitial();
      expect(ads.todayInterstitialCount, equals(2));
    });
  });

  group('FakeIapService', () {
    late FakeIapService iap;

    setUp(() {
      iap = FakeIapService();
    });

    test('Başlangıçta hiçbir satın alım yok', () {
      expect(iap.isAdFreePurchased, isFalse);
      expect(iap.isStarterPackPurchased, isFalse);
    });

    test('Reklamsız paket başarıyla satın alınır', () async {
      final result = await iap.purchaseRemoveAds();
      expect(result, equals(PurchaseState.purchased));
      expect(iap.isAdFreePurchased, isTrue);
    });

    test('Başlangıç paketi başarıyla satın alınır', () async {
      final result = await iap.purchaseStarterPack();
      expect(result, equals(PurchaseState.purchased));
      expect(iap.isStarterPackPurchased, isTrue);
    });

    test('Simüle edilmiş hata durumunda satın alma başarısız', () async {
      iap.simulatePurchaseFailure = true;

      final adsResult = await iap.purchaseRemoveAds();
      expect(adsResult, equals(PurchaseState.failed));
      expect(iap.isAdFreePurchased, isFalse);

      final starterResult = await iap.purchaseStarterPack();
      expect(starterResult, equals(PurchaseState.failed));
      expect(iap.isStarterPackPurchased, isFalse);
    });

    test('Fiyat metni doğru döner', () {
      expect(iap.getPriceText('arrow_grove_remove_ads'), equals('\$2.99'));
      expect(iap.getPriceText('arrow_grove_starter_pack'), equals('\$0.99'));
      expect(iap.getPriceText('unknown_product'), equals('—'));
    });

    test('initialize başarıyla tamamlanır', () async {
      await iap.initialize();
      // Hata fırlatmamalı
    });

    test('restorePurchases başarıyla tamamlanır', () async {
      await iap.restorePurchases();
      // Hata fırlatmamalı
    });
  });

  group('SaveService Can Yenilenme Sistemi (Her 5 Dakikada 1 Can)', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SaveService.load();
      await SaveService.updateLives(3);
    });

    test('Can 3 iken yenilenme sayacı 0 ve süre boştur', () {
      expect(SaveService.data.currentLives, equals(3));
      expect(SaveService.getSecondsUntilNextLife(), equals(0));
      expect(SaveService.getTimeUntilNextLifeString(), isEmpty);
    });

    test('Can 2ye düştüğünde zaman damgası atanır ve geri sayım başlar', () async {
      await SaveService.updateLives(2);
      expect(SaveService.data.currentLives, equals(2));
      expect(SaveService.data.lastLifeLostTimestamp, greaterThan(0));

      final seconds = SaveService.getSecondsUntilNextLife();
      expect(seconds, greaterThan(290));
      expect(seconds, lessThanOrEqualTo(300));
      expect(SaveService.getTimeUntilNextLifeString(), startsWith('0'));
    });

    test('5 dakika (300.000 ms) geçince 1 can otomatik eklenir', () async {
      await SaveService.updateLives(2);
      final initialTimestamp = SaveService.data.lastLifeLostTimestamp;

      // 5 dakika 1 saniye geçmiş gibi simüle et
      SaveService.data.lastLifeLostTimestamp = initialTimestamp - (5 * 60 * 1000 + 1000);

      final gained = SaveService.syncLivesRegeneration();
      expect(gained, isTrue);
      expect(SaveService.data.currentLives, equals(3));
      expect(SaveService.data.lastLifeLostTimestamp, equals(0));
    });

    test('Can 0 olduğunda 10 dakika sonra 2 can, 15 dakika sonra 3 can dolar', () async {
      await SaveService.updateLives(0);
      final initialTimestamp = SaveService.data.lastLifeLostTimestamp;

      // 10 dakika geçmiş gibi simüle et: 2 can dolmalı
      SaveService.data.lastLifeLostTimestamp = initialTimestamp - (10 * 60 * 1000 + 500);
      SaveService.syncLivesRegeneration();
      expect(SaveService.data.currentLives, equals(2));

      // 15 dakika geçmiş gibi simüle et: 3 can (tamamen) dolmalı
      SaveService.data.lastLifeLostTimestamp = initialTimestamp - (15 * 60 * 1000 + 500);
      SaveService.syncLivesRegeneration();
      expect(SaveService.data.currentLives, equals(3));
    });
  });
}
