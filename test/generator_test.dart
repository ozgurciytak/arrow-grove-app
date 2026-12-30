import 'package:arrow_grove/core/board.dart';
import 'package:arrow_grove/core/generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('generator', () {
    test('üretilen 500 farklı seviyenin tamamı çözülebilir', () {
      for (var seed = 1; seed <= 500; seed++) {
        final size = 4 + (seed % 9); // 4..12
        final board = generateLevel(LevelParams(
          width: size,
          height: size,
          tileCount: (size * size * 0.5).round(),
          seed: seed,
        ));
        expect(isSolvable(board), isTrue, reason: 'seed $seed (${size}x$size)');
      }
    });

    test('seviye numarasından türetilen parametrelerle de her seviye çözülebilir',
        () {
      for (var level = 1; level <= 100; level++) {
        final board = generateLevel(paramsForLevel(level, level * 7919));
        expect(isSolvable(board), isTrue, reason: 'seviye $level');
      }
    });

    test('aynı tohum aynı seviyeyi üretir', () {
      const params = LevelParams(width: 8, height: 8, tileCount: 30, seed: 12345);
      expect(generateLevel(params), equals(generateLevel(params)));
    });

    test('farklı tohumlar farklı seviyeler üretir', () {
      final a = generateLevel(
          const LevelParams(width: 8, height: 8, tileCount: 30, seed: 1));
      final b = generateLevel(
          const LevelParams(width: 8, height: 8, tileCount: 30, seed: 2));
      expect(a, isNot(equals(b)));
    });

    test('istenen taş sayısına ulaşır ve taşlar tahtanın içinde, çakışmadan durur',
        () {
      final board = generateLevel(
          const LevelParams(width: 6, height: 6, tileCount: 20, seed: 99));
      expect(board.tiles, hasLength(20));
      final keys = board.tiles.map((t) => '${t.x},${t.y}').toSet();
      expect(keys, hasLength(20));
      for (final t in board.tiles) {
        expect(t.x, inInclusiveRange(0, 5));
        expect(t.y, inInclusiveRange(0, 5));
      }
    });

    test('tahtadan fazla taş istenirse taş sayısı hücre sayısını aşmaz', () {
      final board = generateLevel(
          const LevelParams(width: 3, height: 3, tileCount: 100, seed: 5));
      expect(board.tiles.length, lessThanOrEqualTo(9));
    });

    test('orta boy seviyelerde en az bir taş başlangıçta kilitli, en az biri açıktır',
        () {
      for (var seed = 1; seed <= 100; seed++) {
        final board = generateLevel(
            LevelParams(width: 8, height: 8, tileCount: 32, seed: seed));
        final free = freeTiles(board).length;
        expect(free, greaterThan(0), reason: 'seed $seed');
        expect(free, lessThan(board.tiles.length), reason: 'seed $seed');
      }
    });

    test('seviye parametreleri 4x4ten başlayıp 12x12de sınırlanır', () {
      expect(paramsForLevel(1, 1).width, 4);
      expect(paramsForLevel(1000, 1).width, 12);
      // 10. seviye "zor": 9. seviyeyle aynı boyutta ama daha yoğun.
      expect(paramsForLevel(10, 1).width, paramsForLevel(9, 1).width);
      expect(paramsForLevel(10, 1).tileCount,
          greaterThan(paramsForLevel(9, 1).tileCount));
    });
  });
}
