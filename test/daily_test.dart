import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arrow_grove/services/daily_service.dart';

void main() {
  group('DailyService - dailySeed', () {
    test('Aynı tarih aynı tohumu üretir (deterministic)', () {
      final date = DateTime(2026, 10, 18);
      final seed1 = DailyService.dailySeed(date);
      final seed2 = DailyService.dailySeed(date);
      expect(seed1, equals(seed2));
    });

    test('Farklı tarihler farklı tohumlar üretir', () {
      final seed1 = DailyService.dailySeed(DateTime(2026, 10, 18));
      final seed2 = DailyService.dailySeed(DateTime(2026, 10, 19));
      expect(seed1, isNot(equals(seed2)));
    });

    test('Tohum her zaman pozitif', () {
      for (int day = 1; day <= 365; day++) {
        final date = DateTime(2026, 1, 1).add(Duration(days: day));
        expect(DailyService.dailySeed(date), greaterThan(0));
      }
    });
  });

  group('DailyService - dailyLevelNumber', () {
    test('Günlük seviye 8-25 arasında', () {
      for (int day = 1; day <= 365; day++) {
        final date = DateTime(2026, 1, 1).add(Duration(days: day));
        final level = DailyService.dailyLevelNumber(date);
        expect(level, greaterThanOrEqualTo(8));
        expect(level, lessThanOrEqualTo(25));
      }
    });
  });

  group('DailyService - currentSeason', () {
    test('Sezon teması null olmaz', () {
      final season = DailyService.currentSeason(DateTime(2026, 10, 18));
      expect(season, isNotNull);
      expect(season.name.isNotEmpty, isTrue);
      expect(season.icon.isNotEmpty, isTrue);
    });

    test('Farklı haftalarda sezon değişir (döngüsel)', () {
      final seasons = <String>{};
      for (int week = 0; week < 8; week++) {
        final date = DateTime(2026, 1, 5).add(Duration(days: week * 7));
        seasons.add(DailyService.currentSeason(date).id);
      }
      // 8 hafta boyunca 4 farklı sezon döngüsü oluşmalı
      expect(seasons.length, equals(4));
    });
  });

  group('DailyService - checkDailyLogin', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('İlk giriş: 1. gün ödülü verilir', () async {
      final today = DateTime(2026, 10, 18);
      final reward = await DailyService.checkDailyLogin(now: today);
      expect(reward, isNotNull);
      expect(reward!.day, equals(1));
      expect(reward.seedReward, equals(2));
    });

    test('Aynı gün ikinci giriş: null döner', () async {
      final today = DateTime(2026, 10, 18);
      await DailyService.checkDailyLogin(now: today);

      final second = await DailyService.checkDailyLogin(now: today);
      expect(second, isNull);
    });

    test('Ardışık günlerde seri artar', () async {
      final day1 = DateTime(2026, 10, 18);
      final day2 = DateTime(2026, 10, 19);
      final day3 = DateTime(2026, 10, 20);

      final r1 = await DailyService.checkDailyLogin(now: day1);
      expect(r1!.day, equals(1));

      final r2 = await DailyService.checkDailyLogin(now: day2);
      expect(r2!.day, equals(2));
      expect(r2.seedReward, equals(3));

      final r3 = await DailyService.checkDailyLogin(now: day3);
      expect(r3!.day, equals(3));
    });

    test('7 günlük seri tamamlanınca bonus verilir', () async {
      for (int i = 0; i < 7; i++) {
        final date = DateTime(2026, 10, 18 + i);
        final reward = await DailyService.checkDailyLogin(now: date);
        expect(reward, isNotNull);
        if (i == 6) {
          expect(reward!.day, equals(7));
          expect(reward.seedReward, equals(10));
          expect(reward.isBonus, isTrue);
        }
      }
    });

    test('Bir gün atlanınca seri sıfırlanır', () async {
      final day1 = DateTime(2026, 10, 18);
      final day3 = DateTime(2026, 10, 20); // 19'u atladık

      await DailyService.checkDailyLogin(now: day1);
      final reward = await DailyService.checkDailyLogin(now: day3);
      expect(reward, isNotNull);
      expect(reward!.day, equals(1)); // Seri sıfırlandı
    });

    test('7 gün sonrası 8. gün yeniden 1. güne döner', () async {
      for (int i = 0; i < 7; i++) {
        await DailyService.checkDailyLogin(now: DateTime(2026, 10, 18 + i));
      }

      final day8 = await DailyService.checkDailyLogin(now: DateTime(2026, 10, 25));
      expect(day8, isNotNull);
      expect(day8!.day, equals(1)); // Döngü başa sardı
    });
  });

  group('DailyService - dailyChallenge', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Başlangıçta günlük seviye tamamlanmamış', () async {
      final completed = await DailyService.isDailyChallengeCompleted(
        now: DateTime(2026, 10, 18),
      );
      expect(completed, isFalse);
    });

    test('Tamamlandı olarak işaretle ve kontrol et', () async {
      final today = DateTime(2026, 10, 18);
      await DailyService.markDailyChallengeCompleted(now: today);

      final completed = await DailyService.isDailyChallengeCompleted(now: today);
      expect(completed, isTrue);
    });

    test('Farklı günde tamamlanmamış görünür', () async {
      await DailyService.markDailyChallengeCompleted(
        now: DateTime(2026, 10, 18),
      );

      final completed = await DailyService.isDailyChallengeCompleted(
        now: DateTime(2026, 10, 19),
      );
      expect(completed, isFalse);
    });
  });

  group('DailyService - rewardCalendar', () {
    test('7 günlük takvim doğru yapıda', () {
      expect(DailyService.rewardCalendar.length, equals(7));
      for (int i = 0; i < 7; i++) {
        expect(DailyService.rewardCalendar[i].day, equals(i + 1));
        expect(DailyService.rewardCalendar[i].seedReward, greaterThan(0));
      }
    });

    test('7. gün bonus olarak işaretli', () {
      expect(DailyService.rewardCalendar[6].isBonus, isTrue);
      expect(DailyService.rewardCalendar[6].seedReward, equals(10));
    });

    test('İlk 6 gün bonus değil', () {
      for (int i = 0; i < 6; i++) {
        expect(DailyService.rewardCalendar[i].isBonus, isFalse);
      }
    });
  });
}
