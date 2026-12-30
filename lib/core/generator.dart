import 'dart:math' as math;

import 'board.dart';

class LevelParams {
  const LevelParams({
    required this.width,
    required this.height,
    required this.tileCount,
    required this.seed,
  });

  final int width;
  final int height;

  /// İstenen taş sayısı. Tahta doldukça daha az taş yerleşebilir.
  final int tileCount;
  final int seed;
}

/// Küçük, hızlı ve tohumlu rastgele sayı üretici (mulberry32).
/// Aynı tohum her zaman aynı diziyi üretir.
class SeededRandom {
  SeededRandom(int seed) : _state = seed & _mask;

  static const int _mask = 0xFFFFFFFF;
  int _state;

  static int _imul(int a, int b) => (a * b) & _mask;

  /// [0, 1) aralığında bir sayı döndürür.
  double next() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _state;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >> 7), t | 61)) & _mask)) & _mask;
    return ((t ^ (t >> 14)) & _mask) / 4294967296.0;
  }
}

bool _pathIsClear(
  int width,
  int height,
  Set<int> occupied,
  int x,
  int y,
  Dir dir,
) {
  final dx = dir.dx;
  final dy = dir.dy;
  var cx = x + dx;
  var cy = y + dy;
  while (cx >= 0 && cy >= 0 && cx < width && cy < height) {
    if (occupied.contains(cy * width + cx)) return false;
    cx += dx;
    cy += dy;
  }
  return true;
}

/// Çözülebilirliği yapı gereği garanti eden üretici.
///
/// Çıkış sırasının tersine yerleştirir: ilk yerleşen taş en son çıkar.
/// Her yeni taşın yolu, o ana kadar yerleşmiş (yani daha geç çıkacak)
/// taşlardan boştur; dolayısıyla taşlar yerleştirme sırasının tersiyle
/// çıkarılabilir.
Board generateLevel(LevelParams params) {
  final width = params.width;
  final height = params.height;
  final rng = SeededRandom(params.seed);
  final target = math.max(0, math.min(params.tileCount, width * height));

  final occupied = <int>{};
  final tiles = <Tile>[];

  while (tiles.length < target) {
    final candidates = <Tile>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (occupied.contains(y * width + x)) continue;
        for (final dir in Dir.values) {
          if (_pathIsClear(width, height, occupied, x, y, dir)) {
            candidates.add(Tile(x, y, dir));
          }
        }
      }
    }
    if (candidates.isEmpty) break;
    final pick = candidates[(rng.next() * candidates.length).floor()];
    tiles.add(pick);
    occupied.add(pick.y * width + pick.x);
  }

  return Board(width, height, tiles);
}

/// Seviye numarasından boyut ve yoğunluk türetir: 4x4'ten 12x12'ye kademeli.
/// 10.000+ seviyeye kadar kesintisiz, dengeli ve deterministik şekilde üretilir.
/// Her 10. seviye "zor" seviyedir ve daha yoğundur.
LevelParams paramsForLevel(int level, int seed) {
  final n = math.max(1, level);
  final size = math.min(12, 4 + (n - 1) ~/ 4);
  final density = math.min(0.6, 0.35 + (n % 100) * 0.002);
  final hard = n % 10 == 0;
  final cells = size * size;
  final effective = hard ? math.min(0.7, density + 0.1) : density;
  final tileCount = (cells * effective).round();
  return LevelParams(
    width: size,
    height: size,
    tileCount: tileCount,
    seed: seed,
  );
}
