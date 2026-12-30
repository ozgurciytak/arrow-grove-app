import 'package:arrow_grove/core/board.dart';
import 'package:arrow_grove/game/arrow_grove_game.dart';
import 'package:arrow_grove/game/tile_component.dart';
import 'package:arrow_grove/screens/level_screen.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Faz 2 - LevelScreen & ArrowGroveGame testleri', () {
    testWidgets('LevelScreen HUD ve buton bileşenlerini doğru çizer', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LevelScreen(levelNumber: 1, initialSeeds: 25),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Seviye Başlığı ve Tohum Sayısı
      expect(find.text('Seviye 1'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);

      // 3 Can (Kalp Simgeleri)
      expect(find.byIcon(Icons.favorite_rounded), findsNWidgets(3));

      // Alt Butonlar (Geri Al ve İpucu)
      expect(find.text('Geri Al'), findsOneWidget);
      expect(find.textContaining('İpucu'), findsOneWidget);

      // Flame GameWidget varlığı
      expect(find.byType(GameWidget<ArrowGroveGame>), findsOneWidget);
    });

    testWidgets('Zor seviyelerde (10, 20...) Zor Seviye etiketi gösterilir', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LevelScreen(levelNumber: 10, initialSeeds: 50),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Seviye 10'), findsOneWidget);
      expect(find.text('Zor Seviye 🌿 2x'), findsOneWidget);
    });

    test('ArrowGroveGame tap mantığı: açık taş çıkar, engelli taş can düşürür, undo çalışır', () async {
      int livesReported = 3;
      bool undoReported = false;

      final game = ArrowGroveGame(
        levelNumber: 1,
        seed: 42,
        onLivesChanged: (l) => livesReported = l,
        onUndoAvailabilityChanged: (u) => undoReported = u,
      );

      game.onGameResize(Vector2(390, 844));
      await game.onLoad();
      await game.ready();

      final initialTileCount = game.currentBoard.tiles.length;
      expect(initialTileCount, greaterThan(0));

      // 1. Açık bir taş bulup dokunma simülasyonu
      final free = freeTiles(game.currentBoard);
      expect(free, isNotEmpty);

      final openTile = free.first;
      final comp = game.boardComponent.getComponentForTile(openTile);
      expect(comp, isNotNull);

      game.handleTileTap(comp!);
      expect(game.currentBoard.tiles.length, equals(initialTileCount - 1));
      expect(undoReported, isTrue);

      // 2. Undo işlemi
      final undoSuccess = game.undoLastMove();
      expect(undoSuccess, isTrue);
      expect(game.currentBoard.tiles.length, equals(initialTileCount));

      // 3. Engelli taş oluşturup dokunma testi
      const blockedTile = Tile(1, 1, Dir.down);
      const blocker = Tile(1, 2, Dir.down);
      game.currentBoard = Board(4, 4, [blockedTile, blocker]);

      final blockedComp = TileComponent(
        tile: blockedTile,
        gridX: 50,
        gridY: 50,
        size: 44,
      );

      game.handleTileTap(blockedComp);
      expect(game.lives, equals(2));
      expect(livesReported, equals(2));
    });

    test('İpucu (Hint) fonksiyonu yolu açık taş bulur ve true döner', () async {
      final game = ArrowGroveGame(
        levelNumber: 1,
        seed: 42,
      );
      game.onGameResize(Vector2(390, 844));
      await game.onLoad();
      await game.ready();

      final hintResult = game.giveHint();
      expect(hintResult, isTrue);
    });
  });
}
