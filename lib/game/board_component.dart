import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../core/board.dart';
import 'arrow_grove_game.dart';
import 'tile_component.dart';

class BoardComponent extends PositionComponent
    with HasGameReference<ArrowGroveGame> {
  BoardComponent({
    required this.board,
  });

  Board board;
  final Map<Tile, TileComponent> _tileComponents = {};

  double cellSize = 0;
  double gridPadding = 8;
  double tileSpacing = 6;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _recalculateLayout();
    _spawnTiles();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _recalculateLayout();
    _updatePositions();
  }

  void _recalculateLayout() {
    // 390x844 ölçeğine uyumlu ortalama: üstte 120px HUD, altta 120px butonlar için boşluk
    final availableWidth = game.size.x - 32;
    final availableHeight = game.size.y - 240;

    final cellW = (availableWidth - (board.width - 1) * tileSpacing) / board.width;
    final cellH = (availableHeight - (board.height - 1) * tileSpacing) / board.height;

    // Minimum dokunma hedefi gereksinimi: en az 44 piksel olmalı
    final computedSize = math.min(cellW, cellH);
    cellSize = math.max(44.0, computedSize);

    final totalGridWidth = board.width * cellSize + (board.width - 1) * tileSpacing;
    final totalGridHeight = board.height * cellSize + (board.height - 1) * tileSpacing;

    size = Vector2(totalGridWidth + gridPadding * 2, totalGridHeight + gridPadding * 2);
    // Ekranın ortasına yerleştir
    position = Vector2(
      (game.size.x - size.x) / 2,
      120 + (availableHeight - size.y) / 2,
    );
  }

  void _spawnTiles() {
    for (final child in [...children]) {
      child.removeFromParent();
    }
    _tileComponents.clear();

    for (final tile in board.tiles) {
      final pos = getTileCenter(tile.x, tile.y);
      final comp = TileComponent(
        tile: tile,
        gridX: pos.x,
        gridY: pos.y,
        size: cellSize,
      );
      _tileComponents[tile] = comp;
      add(comp);
    }
  }

  void _updatePositions() {
    for (final entry in _tileComponents.entries) {
      final pos = getTileCenter(entry.key.x, entry.key.y);
      entry.value.position = pos;
      entry.value.size = Vector2.all(cellSize);
    }
  }

  Vector2 getTileCenter(int x, int y) {
    final startX = gridPadding + cellSize / 2;
    final startY = gridPadding + cellSize / 2;
    return Vector2(
      startX + x * (cellSize + tileSpacing),
      startY + y * (cellSize + tileSpacing),
    );
  }

  TileComponent? getComponentForTile(Tile tile) => _tileComponents[tile];

  void removeTileComponent(Tile tile) {
    final comp = _tileComponents.remove(tile);
    comp?.removeFromParent();
  }

  void addRestoredTile(Tile tile) {
    final pos = getTileCenter(tile.x, tile.y);
    final comp = TileComponent(
      tile: tile,
      gridX: pos.x,
      gridY: pos.y,
      size: cellSize,
    );
    _tileComponents[tile] = comp;
    add(comp);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Tahta arka planı: hafif koyu doğa zemin rengi
    final bgRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Radius.circular(size.x * 0.04),
    );

    final bgPaint = Paint()
      ..color = const Color(0x33000000)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(bgRRect, bgPaint);

    // Boş hücre yuvaları (grid slots)
    final slotPaint = Paint()
      ..color = const Color(0x1AFFFFFF)
      ..style = PaintingStyle.fill;

    for (var y = 0; y < board.height; y++) {
      for (var x = 0; x < board.width; x++) {
        final center = getTileCenter(x, y);
        final slotRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.x, center.y),
            width: cellSize,
            height: cellSize,
          ),
          Radius.circular(cellSize * 0.22),
        );
        canvas.drawRRect(slotRect, slotPaint);
      }
    }
  }
}
