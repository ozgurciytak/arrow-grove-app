import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../data/monetization_config.dart';
import '../game/arrow_grove_game.dart';
import '../services/ads_service.dart';
import '../services/save_service.dart';
import 'garden_screen.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({
    super.key,
    this.levelNumber = 1,
    this.initialSeeds = 0,
    this.adsService,
  });

  final int levelNumber;
  final int initialSeeds;
  final IAdsService? adsService;

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  late int _currentLevel;
  late int _seedCount;
  int _lives = 3;
  int _gameKeyId = 0;
  bool _canUndo = false;
  late ArrowGroveGame _game;
  late final IAdsService _ads;
  Timer? _regenTimer;

  @override
  void initState() {
    super.initState();
    _currentLevel = widget.levelNumber;
    _seedCount = widget.initialSeeds;
    _ads = widget.adsService ?? FakeAdsService();
    _ads.isAdFree = SaveService.data.adFreePurchased;
    final savedLives = SaveService.data.currentLives;
    _lives = savedLives > 0 ? savedLives : 3;
    _initGame(lives: _lives);

    // Her 5 dakikada 1 can dolum kontrolü ve ekrandaki geri sayım sayacı
    _regenTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final gained = SaveService.syncLivesRegeneration();
      if (gained) {
        setState(() {
          _lives = SaveService.data.currentLives;
          _game.lives = _lives;
        });
      } else if (_lives < 3) {
        setState(() {}); // 5 dakikalık geri sayımı ekranda anlık güncelle
      }
    });
  }

  @override
  void dispose() {
    _regenTimer?.cancel();
    super.dispose();
  }

  void _initGame({int? lives}) {
    _lives = lives ?? SaveService.data.currentLives;
    if (_lives <= 0) _lives = 3;
    _gameKeyId++;
    _canUndo = false;
    _game = ArrowGroveGame(
      levelNumber: _currentLevel,
      seed: _currentLevel * 1000 + 42,
      initialSeeds: _seedCount,
      initialLives: _lives,
      onLivesChanged: (newLives) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() => _lives = newLives);
            SaveService.updateLives(newLives);
          }
        });
      },
      onWrongMoveRestart: (remainingLives) {
        if (!mounted) return;
        setState(() {
          _initGame(lives: remainingLives);
        });
      },
      onUndoAvailabilityChanged: (canUndo) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _canUndo = canUndo);
        });
      },
      onLevelCompleted: (stars, seedsEarned) {
        _showLevelCompletedDialog(stars, seedsEarned);
      },
      onGameOver: () {
        SaveService.updateLives(0);
        _showGameOverDialog();
      },
    );
  }



  Future<void> _nextLevel() async {
    if (MonetizationConfig.adsEnabled &&
        _ads.shouldShowInterstitial(levelNumber: _currentLevel, justLost: false)) {
      await _ads.showInterstitial();
    }
    if (!mounted) return;
    setState(() {
      _currentLevel++;
      _initGame(lives: _lives);
    });
  }

  void _showLevelCompletedDialog(int stars, int seedsEarned) {
    setState(() {
      _seedCount += seedsEarned;
    });
    SaveService.addSeeds(seedsEarned);
    SaveService.updateLevel(_currentLevel + 1);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isHard = _currentLevel % 10 == 0;
        return Dialog(
          backgroundColor: const Color(0xFF243328),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tebrikler!',
                  style: Theme.of(ctx).textTheme.headlineMedium?.copyWith(
                        color: const Color(0xFFE8F1D8),
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  isHard ? 'Zor Seviye Geçildi! 🌟' : 'Seviye $_currentLevel Tamamlandı',
                  style: TextStyle(
                    color: isHard ? const Color(0xFFFFD166) : const Color(0xFFA3B18A),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                // Yıldızlar
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final isEarned = index < stars;
                    return Icon(
                      isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isEarned ? const Color(0xFFFFD166) : Colors.white24,
                      size: 44,
                    );
                  }),
                ),
                const SizedBox(height: 24),
                // Tohum Ödülü
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B261D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF344E41)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🌰', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 8),
                      Text(
                        '+$seedsEarned Tohum',
                        style: const TextStyle(
                          color: Color(0xFFE8F1D8),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Aksiyon butonları
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF588157),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _nextLevel();
                    },
                    child: const Text('Sonraki Seviye', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFA3B18A),
                      side: const BorderSide(color: Color(0xFF344E41), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const GardenScreen(),
                        ),
                      );
                      if (mounted) {
                        _seedCount = SaveService.data.seedCount;
                        _nextLevel();
                      }
                    },
                    child: const Text('Bahçeye Git 🌿', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showGameOverDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            final timerString = SaveService.getTimeUntilNextLifeString();
            final currentLives = SaveService.data.currentLives;

            return Dialog(
              backgroundColor: const Color(0xFF243328),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.heart_broken_rounded,
                      color: Color(0xFFE63946),
                      size: 56,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Canlar Tükendi!',
                      style: Theme.of(ctx).textTheme.headlineMedium?.copyWith(
                            color: const Color(0xFFE8F1D8),
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      MonetizationConfig.adsEnabled
                          ? 'Canların her 5 dakikada 1 otomatik dolar. Bekleyebilir veya reklam izleyerek hemen can kazanabilirsin.'
                          : 'Canların her 5 dakikada 1 otomatik dolar. Bekleyebilir veya ${MonetizationConfig.extraLifeSeedCost} tohumla hemen +1 can alabilirsin.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFA3B18A), fontSize: 14),
                    ),
                    if (currentLives < 3 && timerString.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0x33000000),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFFD166).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined, color: Color(0xFFFFD166), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'Yeni can için: $timerString',
                              style: const TextStyle(
                                color: Color(0xFFFFD166),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF3A5A40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          if (MonetizationConfig.adsEnabled) {
                            final rewarded = await _ads.showRewarded(RewardType.extraLife);
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (rewarded) {
                              await SaveService.updateLives(1);
                              if (!mounted) return;
                              setState(() {
                                _initGame(lives: 1);
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('1 Ekstra Can Eklendi!')),
                              );
                            } else {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Reklam yüklenemedi, lütfen tekrar deneyin.')),
                              );
                            }
                          } else {
                            final ok = await SaveService.spendSeeds(MonetizationConfig.extraLifeSeedCost);
                            if (!ctx.mounted) return;
                            if (ok) {
                              await SaveService.updateLives(1);
                              if (!ctx.mounted) return;
                              Navigator.of(ctx).pop();
                              if (!mounted) return;
                              setState(() {
                                _seedCount = SaveService.data.seedCount;
                                _initGame(lives: 1);
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('1 Ekstra Can Eklendi!')),
                              );
                            } else {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Yeterli tohum yok! (${MonetizationConfig.extraLifeSeedCost} tohum gerekli)',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(
                          MonetizationConfig.adsEnabled
                              ? Icons.play_circle_fill_rounded
                              : Icons.favorite_rounded,
                        ),
                        label: const Text(
                          MonetizationConfig.adsEnabled
                              ? '+1 Can Al (Reklam)'
                              : '+1 Can Al (${MonetizationConfig.extraLifeSeedCost} 🌰)',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (currentLives > 0)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF588157),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            _initGame(lives: currentLives);
                          },
                          child: Text('Devam Et ($currentLives Can)', style: const TextStyle(fontSize: 16)),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFA3B18A),
                            side: const BorderSide(color: Color(0xFF344E41), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pop();
                          },
                          child: const Text('Menüye Dön', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHard = _currentLevel % 10 == 0;

    return Scaffold(
      backgroundColor: const Color(0xFF1B261D),
      body: SafeArea(
        child: Stack(
          children: [
            // Flame Oyun Alanı
            Positioned.fill(
              child: GameWidget<ArrowGroveGame>(
                key: ValueKey('game_${_currentLevel}_$_gameKeyId'),
                game: _game,
              ),
            ),

            // Üst HUD (Geri, Seviye, Canlar, Tohum Sayacı)
            Positioned(
              top: 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  IconButton.filledTonal(
                    iconSize: 22,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0x33000000),
                      foregroundColor: const Color(0xFFE8F1D8),
                      minimumSize: const Size(44, 44),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const SizedBox(width: 12),
                  // Seviye Başlığı
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Seviye $_currentLevel',
                          style: const TextStyle(
                            color: Color(0xFFE8F1D8),
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isHard)
                          const Text(
                            'Zor Seviye 🌿 2x',
                            style: TextStyle(
                              color: Color(0xFFFFD166),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Canlar (3 Kalp + 5 Dakika Geri Sayım)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0x33000000),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...List.generate(3, (index) {
                          final isFull = index < _lives;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Icon(
                              isFull ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: isFull ? const Color(0xFFE63946) : Colors.white24,
                              size: 20,
                            ),
                          );
                        }),
                        if (_lives < 3) ...[
                          const SizedBox(width: 6),
                          Text(
                            SaveService.getTimeUntilNextLifeString(),
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Tohum Rozeti
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0x33000000),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🌰', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 4),
                        Text(
                          '$_seedCount',
                          style: const TextStyle(
                            color: Color(0xFFE8F1D8),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Alt Butonlar (Geri Al ve İpucu)
            Positioned(
              bottom: 16,
              left: 24,
              right: 24,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0x44000000),
                          foregroundColor: _canUndo ? const Color(0xFFE8F1D8) : Colors.white30,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: _canUndo ? const Color(0xFF344E41) : Colors.transparent,
                            ),
                          ),
                        ),
                        onPressed: _canUndo ? () => _game.undoLastMove() : null,
                        icon: const Icon(Icons.undo_rounded, size: 22),
                        label: const Text('Geri Al', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0x44000000),
                          foregroundColor: const Color(0xFFFFD166),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFF588157)),
                          ),
                        ),
                        onPressed: () async {
                          if (_seedCount < 1) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('İpucu için en az 1 tohuma ihtiyacın var!')),
                            );
                            return;
                          }

                          final success = _game.giveHint();
                          if (success) {
                            await SaveService.spendSeeds(1);
                            if (mounted) {
                              setState(() {
                                _seedCount = SaveService.data.seedCount;
                              });
                            }
                          } else {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Kullanılabilir ipucu bulunamadı')),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.lightbulb_rounded, size: 22),
                        label: const Text('İpucu (-1 🌰)', style: TextStyle(fontSize: 15)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
