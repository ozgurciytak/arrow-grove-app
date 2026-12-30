import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Günlük giriş ödülü takvimi (7 günlük seri)
class DailyRewardDay {
  const DailyRewardDay({
    required this.day,
    required this.seedReward,
    this.isBonus = false,
  });

  final int day; // 1-7
  final int seedReward;
  final bool isBonus; // 7. gün bonus

  @override
  String toString() => 'Day $day: $seedReward seeds${isBonus ? " (BONUS)" : ""}';
}

/// Haftalık sezon temaları
class SeasonTheme {
  const SeasonTheme({
    required this.id,
    required this.name,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String icon;
  final int accentColor; // ARGB hex
}

/// Günlük servis: giriş ödülü, günlük seviye, sezon
class DailyService {
  static const String _dailyKey = 'arrow_grove_daily';

  /// 7 günlük ödül takvimi
  static const List<DailyRewardDay> rewardCalendar = [
    DailyRewardDay(day: 1, seedReward: 2),
    DailyRewardDay(day: 2, seedReward: 3),
    DailyRewardDay(day: 3, seedReward: 3),
    DailyRewardDay(day: 4, seedReward: 4),
    DailyRewardDay(day: 5, seedReward: 4),
    DailyRewardDay(day: 6, seedReward: 5),
    DailyRewardDay(day: 7, seedReward: 10, isBonus: true),
  ];

  /// Sezon temaları (haftalık döngü)
  static const List<SeasonTheme> seasons = [
    SeasonTheme(id: 'spring', name: 'Bahar', icon: '🌸', accentColor: 0xFFF2A5C7),
    SeasonTheme(id: 'summer', name: 'Yaz', icon: '☀️', accentColor: 0xFFFFD166),
    SeasonTheme(id: 'autumn', name: 'Sonbahar', icon: '🍂', accentColor: 0xFFE07A5F),
    SeasonTheme(id: 'winter', name: 'Kış', icon: '❄️', accentColor: 0xFFA8DADC),
  ];

  /// Günlük seviye tohumu: tarihten deterministik üretim.
  /// Aynı gün herkes aynı seviyeyi görür.
  static int dailySeed(DateTime date) {
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    // Basit ama tutarlı hash: her karakter kodunun ağırlıklı toplamı
    int hash = 0;
    for (int i = 0; i < dateString.length; i++) {
      hash = hash * 31 + dateString.codeUnitAt(i);
      hash &= 0x7FFFFFFF; // 31-bit pozitif tut
    }
    return hash;
  }

  /// Günlük seviye zorluk parametreleri (tarih bazlı)
  static int dailyLevelNumber(DateTime date) {
    // Günlük seviye her zaman orta-zor: 8-25 arası
    return 8 + (dailySeed(date) % 18);
  }

  /// Bugünün tarih anahtarı (YYYY-MM-DD)
  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Bu haftanın sezon teması
  static SeasonTheme currentSeason(DateTime date) {
    // ISO hafta numarasından sezon belirle
    final weekNumber = _isoWeekNumber(date);
    return seasons[weekNumber % seasons.length];
  }

  static int _isoWeekNumber(DateTime date) {
    // ISO 8601 hafta numarası hesaplama
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    final wday = date.weekday; // 1=Pazartesi, 7=Pazar
    final weekNumber = ((dayOfYear - wday + 10) / 7).floor();
    if (weekNumber < 1) {
      // Önceki yılın son haftası
      return _isoWeekNumber(DateTime(date.year - 1, 12, 28));
    }
    if (weekNumber > 52) {
      // Sonraki yılın ilk haftası olabilir
      final dec28 = DateTime(date.year, 12, 28);
      if (date.isAfter(dec28)) return 1;
    }
    return weekNumber;
  }

  /// Günlük giriş kontrolü ve ödül.
  /// Dönüş: null ise bugün zaten ödül alınmış, değilse [DailyRewardDay].
  static Future<DailyRewardDay?> checkDailyLogin({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final todayKey = _dateKey(today);

    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_dailyKey);
    Map<String, dynamic> data;

    if (rawJson != null) {
      try {
        data = jsonDecode(rawJson) as Map<String, dynamic>;
      } catch (_) {
        data = <String, dynamic>{};
      }
    } else {
      data = <String, dynamic>{};
    }

    final lastDate = (data['lastDate'] as String?) ?? '';
    final streak = (data['streak'] as int?) ?? 0;

    // Bugün zaten giriş yapılmış
    if (lastDate == todayKey) return null;

    // Seriyi hesapla
    int newStreak;
    if (lastDate.isEmpty) {
      newStreak = 1;
    } else {
      final lastDay = DateTime.tryParse(lastDate);
      if (lastDay != null) {
        final diff = DateTime(today.year, today.month, today.day)
            .difference(DateTime(lastDay.year, lastDay.month, lastDay.day))
            .inDays;
        if (diff == 1) {
          // Ardışık gün: seriyi sürdür
          newStreak = (streak % 7) + 1;
        } else {
          // Seri koptu: baştan başla
          newStreak = 1;
        }
      } else {
        newStreak = 1;
      }
    }

    // Kaydet
    data['lastDate'] = todayKey;
    data['streak'] = newStreak;
    await prefs.setString(_dailyKey, jsonEncode(data));

    // Ödül
    return rewardCalendar[newStreak - 1];
  }

  /// Günlük seviyeyi tamamladı mı?
  static Future<bool> isDailyChallengeCompleted({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final todayKey = _dateKey(today);

    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_dailyKey);
    if (rawJson == null) return false;

    try {
      final data = jsonDecode(rawJson) as Map<String, dynamic>;
      return data['dailyCompleted'] == todayKey;
    } catch (_) {
      return false;
    }
  }

  /// Günlük seviyeyi tamamlandı olarak işaretle
  static Future<void> markDailyChallengeCompleted({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final todayKey = _dateKey(today);

    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_dailyKey);
    Map<String, dynamic> data;

    if (rawJson != null) {
      try {
        data = jsonDecode(rawJson) as Map<String, dynamic>;
      } catch (_) {
        data = <String, dynamic>{};
      }
    } else {
      data = <String, dynamic>{};
    }

    data['dailyCompleted'] = todayKey;
    await prefs.setString(_dailyKey, jsonEncode(data));
  }

  /// Mevcut giriş serisini oku
  static Future<int> getLoginStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_dailyKey);
    if (rawJson == null) return 0;

    try {
      final data = jsonDecode(rawJson) as Map<String, dynamic>;
      return (data['streak'] as int?) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Günlük verileri sıfırla (test için)
  static Future<void> resetDailyData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dailyKey);
  }
}
