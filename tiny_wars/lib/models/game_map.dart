import 'faction.dart';
import 'grid_pos.dart';
import 'terrain.dart';

/// The static battlefield: a grid of terrain tiles plus the ownership of
/// capturable properties (cities & headquarters).
class GameMap {
  final int width;
  final int height;
  final List<List<TerrainType>> _terrain;
  final Map<GridPos, Faction?> _propertyOwners;

  GameMap({
    required this.width,
    required this.height,
    required List<List<TerrainType>> terrain,
    required Map<GridPos, Faction?> propertyOwners,
  })  : _terrain = terrain,
        _propertyOwners = propertyOwners;

  bool inBounds(GridPos p) =>
      p.x >= 0 && p.x < width && p.y >= 0 && p.y < height;

  TerrainType terrainAt(GridPos p) => _terrain[p.y][p.x];

  Terrain terrainDataAt(GridPos p) => Terrain.all[terrainAt(p)]!;

  bool isProperty(GridPos p) => _propertyOwners.containsKey(p);

  Faction? ownerAt(GridPos p) => _propertyOwners[p];

  void setOwner(GridPos p, Faction owner) {
    if (_propertyOwners.containsKey(p)) {
      _propertyOwners[p] = owner;
    }
  }

  GridPos? headquartersOf(Faction faction) {
    for (final entry in _propertyOwners.entries) {
      if (entry.value == faction &&
          terrainAt(entry.key) == TerrainType.headquarters) {
        return entry.key;
      }
    }
    return null;
  }

  Iterable<GridPos> get allPositions sync* {
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        yield GridPos(x, y);
      }
    }
  }

  Iterable<GridPos> get neighbours4 => const [
        GridPos(1, 0),
        GridPos(-1, 0),
        GridPos(0, 1),
        GridPos(0, -1),
      ];

  Iterable<GridPos> neighboursOf(GridPos p) sync* {
    for (final d in neighbours4) {
      final n = GridPos(p.x + d.x, p.y + d.y);
      if (inBounds(n)) yield n;
    }
  }

  /// Builds the prototype's single skirmish map: a roughly symmetrical
  /// battlefield with a lake in the middle, woods, mountains, roads and
  /// one HQ + a couple of neutral cities for each side.
  factory GameMap.skirmish() {
    const w = 14;
    const h = 10;
    final t = List.generate(h, (_) => List.filled(w, TerrainType.plain));

    void set(int x, int y, TerrainType type) => t[y][x] = type;
    void rect(int x0, int y0, int x1, int y1, TerrainType type) {
      for (var y = y0; y <= y1; y++) {
        for (var x = x0; x <= x1; x++) {
          set(x, y, type);
        }
      }
    }

    // Lake in the centre of the map.
    rect(6, 3, 7, 6, TerrainType.water);

    // Woods scattered on both flanks.
    for (final p in [
      GridPos(2, 1), GridPos(3, 1), GridPos(2, 6), GridPos(3, 7),
      GridPos(11, 1), GridPos(10, 1), GridPos(11, 6), GridPos(10, 7),
      GridPos(5, 8), GridPos(8, 1),
    ]) {
      set(p.x, p.y, TerrainType.forest);
    }

    // Mountains guarding the centre.
    for (final p in [
      GridPos(6, 1), GridPos(7, 8), GridPos(4, 4), GridPos(9, 5),
    ]) {
      set(p.x, p.y, TerrainType.mountain);
    }

    // A horizontal supply road connecting both bases.
    for (var x = 1; x < w - 1; x++) {
      if (t[5][x] == TerrainType.plain) set(x, 5, TerrainType.road);
    }

    // Properties: each side starts with an HQ and a city, plus a
    // contested neutral city in the middle.
    final owners = <GridPos, Faction?>{};

    const blueHq = GridPos(1, 8);
    const blueCity = GridPos(2, 8);
    const redHq = GridPos(12, 1);
    const redCity = GridPos(11, 1);
    const neutralCity = GridPos(6, 8);
    const neutralCity2 = GridPos(7, 1);

    set(blueHq.x, blueHq.y, TerrainType.headquarters);
    set(blueCity.x, blueCity.y, TerrainType.city);
    set(redHq.x, redHq.y, TerrainType.headquarters);
    set(redCity.x, redCity.y, TerrainType.city);
    set(neutralCity.x, neutralCity.y, TerrainType.city);
    set(neutralCity2.x, neutralCity2.y, TerrainType.city);
    owners[blueHq] = Faction.blue;
    owners[blueCity] = Faction.blue;
    owners[redHq] = Faction.red;
    owners[redCity] = Faction.red;
    owners[neutralCity] = null;
    owners[neutralCity2] = null;

    return GameMap(width: w, height: h, terrain: t, propertyOwners: owners);
  }
}
