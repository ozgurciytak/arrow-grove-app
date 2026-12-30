import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../core/board.dart';
import 'arrow_grove_game.dart';

/// Doğa temalı, sakin renk paleti.
class NaturePalette {
  static const Color woodLight = Color(0xFFD4A373);
  static const Color woodDark = Color(0xFF8B5E34);
  static const Color sageGreen = Color(0xFF588157);
  static const Color darkSage = Color(0xFF344E41);
  static const Color mossGreen = Color(0xFFA3B18A);
  static const Color warmCream = Color(0xFFFEFAE0);
  static const Color arrowColor = Color(0xFFF8F9FA);
  static const Color highlightGlow = Color(0xFFFFD166);
  static const Color errorRed = Color(0xFFE63946);
  static const Color tileShadow = Color(0x33000000);
}

class TileComponent extends PositionComponent
    with TapCallbacks, HasGameReference<ArrowGroveGame> {
  TileComponent({
    required this.tile,
    required this.gridX,
    required this.gridY,
    required double size,
  }) : super(
          position: Vector2(gridX, gridY),
          size: Vector2.all(size),
          anchor: Anchor.center,
        );

  final Tile tile;
  final double gridX;
  final double gridY;

  bool isEscaping = false;
  bool isHighlighted = false;
  Color _baseColor = NaturePalette.sageGreen;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // Karoların renk varyantları (doğa temalı yumuşak tonlar)
    final colors = [
      NaturePalette.sageGreen,
      NaturePalette.mossGreen,
      NaturePalette.darkSage,
      NaturePalette.woodLight,
    ];
    _baseColor = colors[(tile.x * 3 + tile.y * 7) % colors.length];
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isEscaping || game.isLevelFinished) return;
    game.handleTileTap(this);
  }

  // Özel güvenli animasyon değişkenleri (Flame Effect hatalarını tamamen önler)
  final Vector2 _animOffset = Vector2.zero();
  bool _isShaking = false;
  double _shakeTimer = 0.0;
  bool _isErrorTinted = false;
  VoidCallback? _onEscapeComplete;

  @override
  void update(double dt) {
    super.update(dt);

    if (isEscaping) {
      final escapeSpeed = math.max(game.size.x, game.size.y) * 3.5;
      _animOffset.x += tile.dir.dx * escapeSpeed * dt;
      _animOffset.y += tile.dir.dy * escapeSpeed * dt;
      position.setValues(gridX + _animOffset.x, gridY + _animOffset.y);

      final dist = _animOffset.length;
      final maxDist = math.max(game.size.x, game.size.y) * 1.5;
      if (dist >= maxDist && _onEscapeComplete != null) {
        final cb = _onEscapeComplete;
        _onEscapeComplete = null;
        cb?.call();
      }
    } else if (_isShaking) {
      _shakeTimer += dt;
      if (_shakeTimer >= 0.25) {
        _isShaking = false;
        _animOffset.setZero();
        position.setValues(gridX, gridY);
      } else {
        // Çarpma ve sarsıntı salınımı (sinüs dalgası)
        final progress = _shakeTimer / 0.25;
        final wave = math.sin(progress * math.pi * 4) * (1.0 - progress) * 8.0;
        _animOffset.setValues(tile.dir.dx * wave, tile.dir.dy * wave);
        position.setValues(gridX + _animOffset.x, gridY + _animOffset.y);
      }
    }
  }

  /// Taşın ok yönünde ekrandan akıcı şekilde çıkış animasyonu
  void animateEscape({required VoidCallback onComplete}) {
    isEscaping = true;
    _onEscapeComplete = onComplete;
  }

  /// Engellenmiş taş için sarsılma / çarpma animasyonu
  void animateBlocked() {
    _isShaking = true;
    _shakeTimer = 0.0;
    _isErrorTinted = true;
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      _isErrorTinted = false;
    });
  }

  /// İpucu için parıldama animasyonu
  void animateHint() {
    isHighlighted = true;
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      isHighlighted = false;
    });
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Radius.circular(size.x * 0.22),
    );

    // Hafif alt gölge
    final shadowPaint = Paint()..color = NaturePalette.tileShadow;
    canvas.drawRRect(rrect.shift(const Offset(0, 3)), shadowPaint);

    // Gövde dolgusu
    final fillPaint = Paint()
      ..color = _isErrorTinted ? NaturePalette.errorRed : _baseColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rrect, fillPaint);

    // Üst kenar parlaklığı (hafif 3D hissi)
    final highlightPaint = Paint()
      ..color = const Color(0x2EFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRRect(rrect.deflate(1.0), highlightPaint);

    // Ok çizimi
    _drawArrow(canvas);
  }

  void _drawArrow(Canvas canvas) {
    final arrowPaint = Paint()
      ..color = NaturePalette.arrowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.5, size.x * 0.09)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final center = Offset(size.x / 2, size.y / 2);
    final len = size.x * 0.26;
    final headLen = size.x * 0.18;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    double angle = 0;
    switch (tile.dir) {
      case Dir.up:
        angle = -math.pi / 2;
        break;
      case Dir.down:
        angle = math.pi / 2;
        break;
      case Dir.left:
        angle = math.pi;
        break;
      case Dir.right:
        angle = 0;
        break;
    }
    canvas.rotate(angle);

    // Ok gövdesi
    canvas.drawLine(
      Offset(-len, 0),
      Offset(len, 0),
      arrowPaint,
    );

    // Ok ucu (baş)
    final path = Path()
      ..moveTo(len - headLen, -headLen * 0.8)
      ..lineTo(len, 0)
      ..lineTo(len - headLen, headLen * 0.8);
    canvas.drawPath(path, arrowPaint);

    canvas.restore();
  }
}
