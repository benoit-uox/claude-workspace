import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Draws one 16×16 tile from the Kenney "Tiny Battle" tileset.
///
/// Each image is a 16×16 PNG pre-loaded as a [ui.Image]; this painter
/// renders it scaled up with nearest-neighbour filtering so the
/// pixel-art style is preserved.
class TilePainter extends CustomPainter {
  final ui.Image image;
  final double opacity;
  final Color? tint;

  const TilePainter({required this.image, this.opacity = 1.0, this.tint});

  @override
  void paint(Canvas canvas, Size size) {
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final dst = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..filterQuality = FilterQuality.none
      ..color = Color.fromRGBO(255, 255, 255, opacity);
    canvas.drawImageRect(image, src, dst, paint);

    if (tint != null) {
      canvas.drawRect(
        dst,
        Paint()..color = tint!.withValues(alpha: 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(TilePainter old) =>
      old.image != image || old.opacity != opacity || old.tint != tint;
}
