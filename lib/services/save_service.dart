import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameSaveData {
  GameSaveData({
    this.currentLevel = 1,
    this.seedCount = 0,
    this.currentLives = 3,
    this.lastLifeLostTimestamp = 0,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.adFreePurchased = false,
    Map<String, int>? gardenItemVariants,
    Set<String>? unlockedGardenItems,
    this.lastDailyDate = '',
    this.loginStreak = 0,
  })  : gardenItemVariants = gardenItemVariants != null ? Map<String, int>.from(gardenItemVariants) : <String, int>{},
        unlockedGardenItems = unlockedGardenItems != null ? Set<String>.from(unlockedGardenItems) : <String>{};

  int currentLevel;
  int seedCount;
  int currentLives;
  int lastLifeLostTimestamp;
  bool soundEnabled;
  bool vibrationEnabled;
  bool adFreePurchased;
  Map<String, int> gardenItemVariants; // item_id -> variant_index
  Set<String> unlockedGardenItems; // Set of unlocked item IDs
  String lastDailyDate;
  int loginStreak;

  Map<String, dynamic> toJson() => {
        'currentLevel': currentLevel,
        'seedCount': seedCount,
        'currentLives': currentLives,
        'lastLifeLostTimestamp': lastLifeLostTimestamp,
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'adFreePurchased': adFreePurchased,
        'gardenItemVariants': gardenItemVariants,
        'unlockedGardenItems': unlockedGardenItems.toList(),
        'lastDailyDate': lastDailyDate,
        'loginStreak': loginStreak,
      };

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    try {
      final unlockedList = json['unlockedGardenItems'];
      final unlockedSet = unlockedList is List
          ? unlockedList.map((e) => e.toString()).toSet()
          : <String>{};

      final variantsRaw = json['gardenItemVariants'];
      final variantsMap = <String, int>{};
      if (variantsRaw is Map) {
        variantsRaw.forEach((key, value) {
          if (value is int) variantsMap[key.toString()] = value;
        });
      }

      return GameSaveData(
        currentLevel: (json['currentLevel'] as int?) ?? 1,
        seedCount: (json['seedCount'] as int?) ?? 0,
        currentLives: (json['currentLives'] as int?) ?? 3,
        lastLifeLostTimestamp: (json['lastLifeLostTimestamp'] as int?) ?? 0,
        soundEnabled: (json['soundEnabled'] as bool?) ?? true,
        vibrationEnabled: (json['vibrationEnabled'] as bool?) ?? true,
        adFreePurchased: (json['adFreePurchased'] as bool?) ?? false,
        gardenItemVariants: variantsMap,
        unlockedGardenItems: unlockedSet,
        lastDailyDate: (json['lastDailyDate'] as String?) ?? '',
        loginStreak: (json['loginStreak'] as int?) ?? 0,
      );
    } catch (_) {
      // Bozuk veri varsa varsayılana dön
      return GameSaveData();
    }
  }
}

class SaveService {
  static const String _saveKey = 'arrow_grove_save_data';
  static const int maxLives = 3;
  static const int lifeRegenIntervalMs = 5 * 60 * 1000; // 5 dakika (300 saniye)

  static GameSaveData _cachedData = GameSaveData();
  static GameSaveData get data => _cachedData;

  static Future<GameSaveData> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_saveKey);
      if (jsonString == null || jsonString.isEmpty) {
        _cachedData = GameSaveData();
        return _cachedData;
      }

      final decoded = jsonDecode(jsonString);
      if (decoded is Map<String, dynamic>) {
        _cachedData = GameSaveData.fromJson(decoded);
      } else {
        _cachedData = GameSaveData();
      }
    } catch (_) {
      // Bozuk veri durumunda oyun çökmez, varsayılan ayarlara döner
      _cachedData = GameSaveData();
    }
    // Uygulama kapalıyken veya açılışta geçen 5 dakikalık sürelere göre canları doldur
    syncLivesRegeneration();
    return _cachedData;
  }

  static Future<bool> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(_cachedData.toJson());
      return await prefs.setString(_saveKey, jsonString);
    } catch (_) {
      return false;
    }
  }

  /// Can yenilenme kontrolü: Her 5 dakikada 1 can ekler (en fazla 3 can).
  /// Can sayısı değiştiyse true döner.
  static bool syncLivesRegeneration() {
    if (_cachedData.currentLives >= maxLives) {
      if (_cachedData.lastLifeLostTimestamp != 0) {
        _cachedData.lastLifeLostTimestamp = 0;
        save();
      }
      return false;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    if (_cachedData.lastLifeLostTimestamp <= 0) {
      _cachedData.lastLifeLostTimestamp = now;
      save();
      return false;
    }

    final elapsed = now - _cachedData.lastLifeLostTimestamp;
    final gained = elapsed ~/ lifeRegenIntervalMs;

    if (gained > 0) {
      final newLives = (_cachedData.currentLives + gained).clamp(0, maxLives);
      _cachedData.currentLives = newLives;
      if (newLives >= maxLives) {
        _cachedData.lastLifeLostTimestamp = 0;
      } else {
        _cachedData.lastLifeLostTimestamp += gained * lifeRegenIntervalMs;
      }
      save();
      return true;
    }
    return false;
  }

  /// Bir sonraki can dolumuna kalan saniyeyi döner. Can doluysa 0 döner.
  static int getSecondsUntilNextLife() {
    syncLivesRegeneration();
    if (_cachedData.currentLives >= maxLives || _cachedData.lastLifeLostTimestamp <= 0) {
      return 0;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = now - _cachedData.lastLifeLostTimestamp;
    final remainingMs = lifeRegenIntervalMs - (elapsed % lifeRegenIntervalMs);
    return (remainingMs / 1000).ceil().clamp(0, 300);
  }

  /// Bir sonraki can için MM:SS formatında metin (örn. "04:32")
  static String getTimeUntilNextLifeString() {
    final sec = getSecondsUntilNextLife();
    if (sec <= 0) return '';
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  static Future<void> updateLevel(int newLevel) async {
    if (newLevel > _cachedData.currentLevel) {
      _cachedData.currentLevel = newLevel;
      await save();
    }
  }

  static Future<void> updateLives(int lives) async {
    final clamped = lives.clamp(0, maxLives);
    if (clamped < maxLives) {
      if (_cachedData.currentLives >= maxLives || _cachedData.lastLifeLostTimestamp <= 0) {
        _cachedData.lastLifeLostTimestamp = DateTime.now().millisecondsSinceEpoch;
      }
    } else {
      _cachedData.lastLifeLostTimestamp = 0;
    }
    _cachedData.currentLives = clamped;
    await save();
  }

  static Future<void> addSeeds(int count) async {
    _cachedData.seedCount += count;
    await save();
  }

  static Future<bool> spendSeeds(int count) async {
    if (_cachedData.seedCount >= count) {
      _cachedData.seedCount -= count;
      await save();
      return true;
    }
    return false;
  }

  static Future<void> toggleSound() async {
    _cachedData.soundEnabled = !_cachedData.soundEnabled;
    await save();
  }

  static Future<void> toggleVibration() async {
    _cachedData.vibrationEnabled = !_cachedData.vibrationEnabled;
    await save();
  }

  static Future<void> unlockGardenItem(String itemId, {int variant = 0}) async {
    _cachedData.unlockedGardenItems.add(itemId);
    _cachedData.gardenItemVariants[itemId] = variant;
    await save();
  }

  static Future<void> setGardenItemVariant(String itemId, int variant) async {
    _cachedData.gardenItemVariants[itemId] = variant;
    await save();
  }

  static Future<void> setAdFree(bool value) async {
    _cachedData.adFreePurchased = value;
    await save();
  }

  static Future<void> resetAll() async {
    _cachedData = GameSaveData();
    await save();
  }
}
