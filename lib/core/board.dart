/// Oyun kuralları: saf Dart. Flutter'a ve Flame'e bağımlı değildir.
library;

enum Dir { up, down, left, right }

extension DirVector on Dir {
  int get dx => switch (this) {
        Dir.left => -1,
        Dir.right => 1,
        Dir.up || Dir.down => 0,
      };

  int get dy => switch (this) {
        Dir.up => -1,
        Dir.down => 1,
        Dir.left || Dir.right => 0,
      };
}

class Tile {
  const Tile(this.x, this.y, this.dir);

  final int x;
  final int y;
  final Dir dir;

  @override
  bool operator ==(Object other) =>
      other is Tile && other.x == x && other.y == y && other.dir == dir;

  @override
  int get hashCode => Object.hash(x, y, dir);

  @override
  String toString() => 'Tile($x, $y, ${dir.name})';
}

class Board {
  Board(this.width, this.height, [Iterable<Tile> tiles = const <Tile>[]])
      : tiles = List<Tile>.unmodifiable(tiles);

  final int width;
  final int height;
  final List<Tile> tiles;

  bool inBounds(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  Tile? tileAt(int x, int y) {
    for (final tile in tiles) {
      if (tile.x == x && tile.y == y) return tile;
    }
    return null;
  }

  Board withoutTile(Tile tile) =>
      Board(width, height, tiles.where((t) => t != tile));

  @override
  bool operator ==(Object other) {
    if (other is! Board ||
        other.width != width ||
        other.height != height ||
        other.tiles.length != tiles.length) {
      return false;
    }
    for (var i = 0; i < tiles.length; i++) {
      if (tiles[i] != other.tiles[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(width, height, Object.hashAll(tiles));
}

enum TapOutcome { cleared, blocked, empty }

class TapResult {
  const TapResult(this.board, this.outcome);

  final Board board;
  final TapOutcome outcome;
}

/// Taşın okunun yönündeki tüm hücreler boşsa taş tahtadan çıkabilir.
bool canExit(Board board, Tile tile) {
  final dx = tile.dir.dx;
  final dy = tile.dir.dy;
  var x = tile.x + dx;
  var y = tile.y + dy;
  while (board.inBounds(x, y)) {
    if (board.tileAt(x, y) != null) return false;
    x += dx;
    y += dy;
  }
  return true;
}

/// Verilen hücreye dokunmayı çözer. Girdi tahtasını değiştirmez.
TapResult tap(Board board, int x, int y) {
  final tile = board.tileAt(x, y);
  if (tile == null) return TapResult(board, TapOutcome.empty);
  if (!canExit(board, tile)) return TapResult(board, TapOutcome.blocked);
  return TapResult(board.withoutTile(tile), TapOutcome.cleared);
}

bool isSolved(Board board) => board.tiles.isEmpty;

List<Tile> freeTiles(Board board) =>
    board.tiles.where((t) => canExit(board, t)).toList();

/// Çözücü. Bir taşı çıkarmak başka bir taşı asla kapatmaz, yalnızca açar;
/// bu yüzden açık taşları sırayla çıkarmak, çözüm varsa mutlaka çözüme ulaşır.
/// Çözüm yoksa null döndürür.
List<Tile>? solve(Board board) {
  final order = <Tile>[];
  var current = board;
  while (!isSolved(current)) {
    final free = freeTiles(current);
    if (free.isEmpty) return null;
    final next = free.first;
    order.add(next);
    current = current.withoutTile(next);
  }
  return order;
}

bool isSolvable(Board board) => solve(board) != null;
