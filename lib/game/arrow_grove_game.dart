import 'package:flame/game.dart';
import 'package:flutter/services.dart';

import '../core/board.dart';
import '../core/generator.dart';
import '../services/save_service.dart';
import 'board_component.dart';
import 'hand_tutorial_component.dart';
import 'tile_component.dart';

class ArrowGroveGame extends FlameGame {
  ArrowGroveGame({
    required this.levelNumber,
    required this.seed,
    this.initialSeeds = 0,
    int initialLives = 3,
    this.onLivesChanged,
    this.onLevelCompleted,
    this.onGameOver,
    this.onWrongMoveRestart,
    this.onUndoAvailabilityChanged,
  }) : lives = initialLives;

  final int levelNumber;
  final int seed;
  final int initialSeeds;

  final void Function(int lives)? onLivesChanged;
  final void Function(int stars, int seedsEarned)? onLevelCompleted;
  final VoidCallback? onGameOver;
  final void Function(int remainingLives)? onWrongMoveRestart;
  final void Function(bool canUndo)? onUndoAvailabilityChanged;

  late Board currentBoard;
  late BoardComponent boardComponent;

  int lives;
  bool isLevelFinished = false;
  final List<Tile> _history = [];
  HandTutorialComponent? _tutorialHand;

  bool get isHardLevel => levelNumber > 0 && levelNumber % 10 == 0;
  bool get canUndo => _history.isNotEmpty && !isLevelFinished;

  @override
  Color backgroundColor() => const Color(0xFF1B261D); // Doğa temalı derin orman yeşili

  @override
  Future<void> onLoad() async {
    super.onLoad();

    final params = paramsForLevel(levelNumber, seed);
    currentBoard = generateLevel(params);

    boardComponent = BoardComponent(board: currentBoard);
    await add(boardComponent);

    // İlk 5 seviyede metinsiz öğretici: açık bir taşın üzerine parmak gösterilir
    if (levelNumber <= 5) {
      final free = freeTiles(currentBoard);
      if (free.isNotEmpty) {
        final target = free.first;
        final targetPos = boardComponent.position + boardComponent.getTileCenter(target.x, target.y);
        _tutorialHand = HandTutorialComponent(targetPosition: targetPos);
        add(_tutorialHand!);
      }
    }

    onLivesChanged?.call(lives);
    onUndoAvailabilityChanged?.call(canUndo);
  }

  void handleTileTap(TileComponent tileComponent) {
    if (isLevelFinished) return;

    if (_tutorialHand != null) {
      _tutorialHand!.removeFromParent();
      _tutorialHand = null;
    }

    final tile = tileComponent.tile;
    final result = tap(currentBoard, tile.x, tile.y);

    if (result.outcome == TapOutcome.cleared) {
      // Yolu açık taş başarıyla çıkar
      if (SaveService.data.vibrationEnabled) {
        HapticFeedback.lightImpact();
      }
      if (SaveService.data.soundEnabled) {
        SystemSound.play(SystemSoundType.click);
      }
      currentBoard = result.board;
      _history.add(tile);
      onUndoAvailabilityChanged?.call(canUndo);

      tileComponent.animateEscape(
        onComplete: () {
          boardComponent.removeTileComponent(tile);
          _checkWinCondition();
        },
      );
    } else if (result.outcome == TapOutcome.blocked) {
      // Yolu kapalı taşa dokunuldu: taş sarsılır, 1 can düşer
      if (SaveService.data.vibrationEnabled) {
        HapticFeedback.heavyImpact();
      }
      if (SaveService.data.soundEnabled) {
        SystemSound.play(SystemSoundType.alert);
      }
      tileComponent.animateBlocked();
      lives--;
      onLivesChanged?.call(lives);

      isLevelFinished = true;
      if (lives <= 0) {
        onGameOver?.call();
      } else {
        // Yanlışa basınca can düşer, oyun devam etmez, tahta sıfırlanıp kalan canla yeni oyun başlar
        Future.delayed(const Duration(milliseconds: 400), () {
          onWrongMoveRestart?.call(lives);
        });
      }
    }
  }

  void _checkWinCondition() {
    if (isSolved(currentBoard) && !isLevelFinished) {
      isLevelFinished = true;
      if (SaveService.data.vibrationEnabled) {
        HapticFeedback.mediumImpact();
      }

      // Kalan cana göre yıldız ve tohum hesaplama:
      // 3 can = 3 tohum, 2 can = 2 tohum, 1 can = 1 tohum.
      // Zor seviyelerde 2 kat ödül!
      final stars = lives.clamp(1, 3);
      final baseSeeds = stars;
      final finalSeeds = isHardLevel ? baseSeeds * 2 : baseSeeds;

      onLevelCompleted?.call(stars, finalSeeds);
    }
  }

  /// Geri Al (Undo): son çıkan taşı tahtaya geri yerleştirir
  bool undoLastMove() {
    if (!canUndo) return false;

    final lastTile = _history.removeLast();
    currentBoard = Board(
      currentBoard.width,
      currentBoard.height,
      [...currentBoard.tiles, lastTile],
    );

    boardComponent.board = currentBoard;
    boardComponent.addRestoredTile(lastTile);

    onUndoAvailabilityChanged?.call(canUndo);
    return true;
  }

  /// İpucu (Hint): yolu açık olan bir taşı parıldatır
  bool giveHint() {
    if (isLevelFinished) return false;

    final available = freeTiles(currentBoard);
    if (available.isEmpty) return false;

    final targetTile = available.first;
    final comp = boardComponent.getComponentForTile(targetTile);
    if (comp != null) {
      comp.animateHint();
      return true;
    }
    return false;
  }

  /// Can ekleme (ödüllü reklam veya ekstra can)
  void addLife() {
    if (lives < 3) {
      lives++;
      isLevelFinished = false;
      onLivesChanged?.call(lives);
    }
  }
}
