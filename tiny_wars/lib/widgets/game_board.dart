import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/faction.dart';
import '../models/game_state.dart';
import '../models/grid_pos.dart';
import '../models/terrain.dart';
import '../models/unit.dart';
import 'tile_cache.dart';
import 'tile_painter.dart';

/// Size of each tile on-screen in logical pixels.
const double kTileSize = 48.0;

/// The zoomable/pannable game grid.  Each tap is routed to [GameState.tapTile].
class GameBoard extends StatelessWidget {
  const GameBoard({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final map = state.map;
    final totalWidth = map.width * kTileSize;
    final totalHeight = map.height * kTileSize;

    return InteractiveViewer(
      minScale: 0.5,
      maxScale: 3.0,
      constrained: false,
      child: SizedBox(
        width: totalWidth,
        height: totalHeight,
        child: GestureDetector(
          onTapDown: (details) {
            final x = (details.localPosition.dx / kTileSize).floor();
            final y = (details.localPosition.dy / kTileSize).floor();
            final pos = GridPos(x, y);
            if (map.inBounds(pos)) state.tapTile(pos);
          },
          child: CustomPaint(
            size: Size(totalWidth, totalHeight),
            painter: _BoardPainter(state: state),
          ),
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final GameState state;

  const _BoardPainter({required this.state}) : super(repaint: state);

  @override
  void paint(Canvas canvas, Size size) {
    final map = state.map;
    final cache = TileCache.instance;

    for (var y = 0; y < map.height; y++) {
      for (var x = 0; x < map.width; x++) {
        final pos = GridPos(x, y);
        final rect = Rect.fromLTWH(
          x * kTileSize, y * kTileSize, kTileSize, kTileSize,
        );

        // --- terrain layer ---
        final terrainData = map.terrainDataAt(pos);
        final owner = map.ownerAt(pos);
        final terrainIdx = terrainData.tileIndexFor(owner);
        _drawTile(canvas, rect, cache[terrainIdx]);

        // --- overlay: reachable tiles ---
        if (state.reachableTiles.containsKey(pos)) {
          canvas.drawRect(
            rect,
            Paint()..color = const Color(0x553DA5E0),
          );
        }

        // --- overlay: attackable targets ---
        if (state.attackableTargets.contains(pos)) {
          canvas.drawRect(
            rect,
            Paint()..color = const Color(0x88E0533D),
          );
        }

        // --- selection ring ---
        if (state.selectedUnit?.position == pos) {
          canvas.drawRect(
            rect.deflate(1),
            Paint()
              ..color = Colors.yellow
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5,
          );
        }

        // --- unit layer ---
        final unit = state.unitAt(pos);
        if (unit != null && unit.isAlive) {
          _drawUnit(canvas, rect, unit, cache);
        }
      }
    }
  }

  void _drawTile(Canvas canvas, Rect dst, ui.Image? image) {
    if (image == null) {
      canvas.drawRect(dst, Paint()..color = const Color(0xFF3A5F3A));
      return;
    }
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.none,
    );
  }

  void _drawUnit(Canvas canvas, Rect tileRect, Unit unit, TileCache cache) {
    final tileIdx = unit.type.tileIndexFor(unit.owner);
    final image = cache[tileIdx];

    // Greyed out if already acted.
    final opacity = (unit.hasMoved || unit.hasActed) ? 0.45 : 1.0;
    final tint = unit.owner == Faction.blue
        ? null
        : const Color(0x00000000); // red units use their own art colour

    final unitRect = tileRect.deflate(2);
    if (image == null) {
      canvas.drawRect(
        unitRect,
        Paint()
          ..color = unit.owner.color.withValues(alpha: opacity)
          ..style = PaintingStyle.fill,
      );
    } else {
      final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
      canvas.drawImageRect(
        image,
        src,
        unitRect,
        Paint()
          ..filterQuality = FilterQuality.none
          ..color = Color.fromRGBO(255, 255, 255, opacity),
      );
      if (tint != null) {
        canvas.drawRect(unitRect, Paint()..color = tint);
      }
    }

    // HP bar (shown below the unit sprite when HP < 100).
    if (unit.hp < unit.type.maxHp) {
      final barY = tileRect.bottom - 6;
      final barW = tileRect.width - 4;
      final barX = tileRect.left + 2;

      canvas.drawRect(
        Rect.fromLTWH(barX, barY, barW, 4),
        Paint()..color = Colors.black54,
      );
      final filled = barW * unit.hpFraction;
      final hpColor = unit.hpFraction > 0.5
          ? Colors.greenAccent
          : unit.hpFraction > 0.25
              ? Colors.orangeAccent
              : Colors.redAccent;
      canvas.drawRect(
        Rect.fromLTWH(barX, barY, filled, 4),
        Paint()..color = hpColor,
      );
    }
  }

  @override
  bool shouldRepaint(_BoardPainter old) => true;
}
