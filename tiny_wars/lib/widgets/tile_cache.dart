import 'dart:ui' as ui;
import 'package:flutter/services.dart';

/// Loads and caches every tile PNG so they are not decoded on every frame.
///
/// Call [TileCache.instance.load()] once at app-start (inside
/// `initState`) before building the game board.
class TileCache {
  TileCache._();
  static final instance = TileCache._();

  final Map<int, ui.Image> _cache = {};
  bool _loaded = false;

  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    for (var i = 0; i < 198; i++) {
      final path = 'assets/tiles/tile_${i.toString().padLeft(4, '0')}.png';
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _cache[i] = frame.image;
    }
    _loaded = true;
  }

  ui.Image? operator [](int index) => _cache[index];
}
