import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'arrow_grove_game.dart';

/// İlk 5 seviyede metinsiz, parmak animasyonuyla mekaniği gösteren bileşen.
class HandTutorialComponent extends PositionComponent
    with HasGameReference<ArrowGroveGame> {
  HandTutorialComponent({required Vector2 targetPosition})
      : super(
          position: targetPosition + Vector2(10, 20),
          size: Vector2.all(44),
          anchor: Anchor.center,
        );

  late final Vector2 _basePosition;
  double _elapsed = 0.0;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    _basePosition = position.clone();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    // Yukarı-aşağı akıcı parmak dokunma (tap) hareketi
    final offset = math.sin(_elapsed * 5.0) * 8.0;
    position.y = _basePosition.y + offset;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: '👆',
        style: TextStyle(fontSize: 34),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(canvas, Offset.zero);
  }
}
