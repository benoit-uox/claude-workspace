import 'faction.dart';

/// Terrain types found on the battle map.
///
/// Each terrain defines how costly it is to cross for the different
/// movement types and how much defensive cover it grants to the unit
/// standing on it (in "stars", 0-4, each star reduces incoming damage
/// by 10%, just like in Advance Wars).
enum TerrainType {
  plain,
  forest,
  mountain,
  water,
  road,
  city,
  headquarters,
}

class Terrain {
  final TerrainType type;
  final String name;
  final int defenseStars;
  final int tileIndex;
  /// Movement cost for each move type. `null` means impassable.
  final Map<MoveKind, int?> moveCost;

  const Terrain({
    required this.type,
    required this.name,
    required this.defenseStars,
    required this.tileIndex,
    required this.moveCost,
  });

  int? costFor(MoveKind kind) => moveCost[kind];

  static const Map<TerrainType, Terrain> all = {
    TerrainType.plain: Terrain(
      type: TerrainType.plain,
      name: 'Plaine',
      defenseStars: 0,
      tileIndex: 0,
      moveCost: {
        MoveKind.foot: 1,
        MoveKind.wheels: 1,
        MoveKind.treads: 1,
        MoveKind.air: 1,
      },
    ),
    TerrainType.road: Terrain(
      type: TerrainType.road,
      name: 'Route',
      defenseStars: 0,
      tileIndex: 109,
      moveCost: {
        MoveKind.foot: 1,
        MoveKind.wheels: 1,
        MoveKind.treads: 1,
        MoveKind.air: 1,
      },
    ),
    TerrainType.forest: Terrain(
      type: TerrainType.forest,
      name: 'Forêt',
      defenseStars: 1,
      tileIndex: 5,
      moveCost: {
        MoveKind.foot: 1,
        MoveKind.wheels: 2,
        MoveKind.treads: 2,
        MoveKind.air: 1,
      },
    ),
    TerrainType.mountain: Terrain(
      type: TerrainType.mountain,
      name: 'Montagne',
      defenseStars: 2,
      tileIndex: 130,
      moveCost: {
        MoveKind.foot: 2,
        MoveKind.wheels: null,
        MoveKind.treads: 3,
        MoveKind.air: 1,
      },
    ),
    TerrainType.water: Terrain(
      type: TerrainType.water,
      name: 'Eau',
      defenseStars: 0,
      tileIndex: 37,
      moveCost: {
        MoveKind.foot: null,
        MoveKind.wheels: null,
        MoveKind.treads: null,
        MoveKind.air: 1,
      },
    ),
    TerrainType.city: Terrain(
      type: TerrainType.city,
      name: 'Ville',
      defenseStars: 1,
      tileIndex: 8,
      moveCost: {
        MoveKind.foot: 1,
        MoveKind.wheels: 1,
        MoveKind.treads: 1,
        MoveKind.air: 1,
      },
    ),
    TerrainType.headquarters: Terrain(
      type: TerrainType.headquarters,
      name: 'Quartier général',
      defenseStars: 2,
      tileIndex: 14,
      moveCost: {
        MoveKind.foot: 1,
        MoveKind.wheels: 1,
        MoveKind.treads: 1,
        MoveKind.air: 1,
      },
    ),
  };

  /// Whether a property (city/HQ) can be captured by infantry-like units.
  bool get isCapturable =>
      type == TerrainType.city || type == TerrainType.headquarters;

  /// The tile to draw for this terrain, taking the owning faction's
  /// colour into account for capturable properties (cities/HQs are drawn
  /// in grey when neutral, and in the owner's colour otherwise - the
  /// tileset repeats the same building art once per faction colour, 18
  /// tiles further down the sheet for each colour band).
  int tileIndexFor(Faction? owner) {
    if (!isCapturable || owner == null) return tileIndex;
    final ownerBand = owner == Faction.blue ? 2 : 3; // grey=0, blue=2, red=3
    return tileIndex + ownerBand * 18;
  }
}

/// The way a unit moves across the map. Determines which terrain it can
/// cross and at what cost.
enum MoveKind { foot, wheels, treads, air }
