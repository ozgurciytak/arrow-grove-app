import 'package:arrow_grove/core/board.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('board.tap', () {
    test('yolu açık taş tahtadan çıkar', () {
      final board = Board(3, 3, const [Tile(1, 1, Dir.right)]);
      final result = tap(board, 1, 1);
      expect(result.outcome, TapOutcome.cleared);
      expect(result.board.tiles, isEmpty);
      expect(isSolved(result.board), isTrue);
    });

    test('yolunda taş olan taş çıkamaz ve tahta değişmez', () {
      final board = Board(4, 1, const [
        Tile(0, 0, Dir.right),
        Tile(2, 0, Dir.up),
      ]);
      final result = tap(board, 0, 0);
      expect(result.outcome, TapOutcome.blocked);
      expect(identical(result.board, board), isTrue);
    });

    test('boş hücreye dokunmak hiçbir şey yapmaz', () {
      final board = Board(3, 3, const [Tile(0, 0, Dir.up)]);
      final result = tap(board, 2, 2);
      expect(result.outcome, TapOutcome.empty);
      expect(identical(result.board, board), isTrue);
    });

    test('kenardaki ve dışa bakan taş her zaman çıkar', () {
      final board = Board(3, 3, const [Tile(0, 0, Dir.up)]);
      expect(canExit(board, board.tiles.first), isTrue);
    });

    test('girdi tahtasını değiştirmez', () {
      final board = Board(3, 3, const [Tile(1, 1, Dir.down)]);
      tap(board, 1, 1);
      expect(board.tiles, hasLength(1));
    });

    test('taş çıkınca arkasındaki taş açılır', () {
      final board = Board(4, 1, const [
        Tile(0, 0, Dir.right),
        Tile(2, 0, Dir.right),
      ]);
      expect(tap(board, 0, 0).outcome, TapOutcome.blocked);
      final afterFirst = tap(board, 2, 0);
      expect(afterFirst.outcome, TapOutcome.cleared);
      expect(tap(afterFirst.board, 0, 0).outcome, TapOutcome.cleared);
    });
  });

  group('board.solve', () {
    test('çözülebilir tahtada tüm taşları çıkaran bir sıra verir', () {
      final board = Board(4, 1, const [
        Tile(0, 0, Dir.right),
        Tile(2, 0, Dir.right),
      ]);
      final order = solve(board);
      expect(order, isNotNull);
      expect(order, hasLength(2));
    });

    test('birbirini kilitleyen taşlar çözülemez olarak bulunur', () {
      final board = Board(2, 1, const [
        Tile(0, 0, Dir.right),
        Tile(1, 0, Dir.left),
      ]);
      expect(isSolvable(board), isFalse);
      expect(solve(board), isNull);
    });
  });
}
