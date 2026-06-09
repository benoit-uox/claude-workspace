import '../models/game_map.dart';
import '../models/grid_pos.dart';
import '../models/unit.dart';

/// Computes how far units can move across the map (Dijkstra over terrain
/// movement costs) and the shortest path to a destination.
class MovementRange {
  /// Tiles reachable from [unit]'s position together with the cheapest
  /// cost to reach them, respecting terrain costs, the unit's move range
  /// and the fact that tiles occupied by other units (other than the
  /// mover itself) block passage - exactly like in Advance Wars, you
  /// cannot move through enemy units, and you cannot stop on a tile
  /// occupied by an ally either.
  static Map<GridPos, int> reachableTiles(
    GameMap map,
    Unit unit,
    List<Unit> allUnits,
  ) {
    final occupied = <GridPos, Unit>{
      for (final u in allUnits)
        if (u.isAlive && u.id != unit.id) u.position: u,
    };

    final costSoFar = <GridPos, int>{unit.position: 0};
    final frontier = <GridPos>[unit.position];

    while (frontier.isNotEmpty) {
      // Simple O(n^2) Dijkstra: fine for maps this small.
      frontier.sort((a, b) => costSoFar[a]!.compareTo(costSoFar[b]!));
      final current = frontier.removeAt(0);
      final currentCost = costSoFar[current]!;

      for (final next in map.neighboursOf(current)) {
        final occupant = occupied[next];
        if (occupant != null && occupant.owner != unit.owner) {
          continue; // Can't move through enemy units.
        }
        final terrainCost = map.terrainDataAt(next).costFor(unit.type.moveKind);
        if (terrainCost == null) continue; // Impassable for this move type.

        final newCost = currentCost + terrainCost;
        if (newCost > unit.type.moveRange) continue;
        if (costSoFar.containsKey(next) && costSoFar[next]! <= newCost) {
          continue;
        }
        costSoFar[next] = newCost;
        frontier.add(next);
      }
    }

    // You may path *through* allies but not *stop* on them.
    costSoFar.removeWhere((pos, _) {
      final occupant = occupied[pos];
      return occupant != null && occupant.owner == unit.owner;
    });

    return costSoFar;
  }

  /// Shortest walkable path (inclusive of start & destination) from the
  /// unit's position to [destination], or `null` if unreachable. Used
  /// purely for animating the move; the range check above is what
  /// actually gates legality.
  static List<GridPos>? pathTo(
    GameMap map,
    Unit unit,
    GridPos destination,
    List<Unit> allUnits,
  ) {
    final occupied = <GridPos, Unit>{
      for (final u in allUnits)
        if (u.isAlive && u.id != unit.id) u.position: u,
    };

    final cameFrom = <GridPos, GridPos>{};
    final costSoFar = <GridPos, int>{unit.position: 0};
    final frontier = <GridPos>[unit.position];

    while (frontier.isNotEmpty) {
      frontier.sort((a, b) => costSoFar[a]!.compareTo(costSoFar[b]!));
      final current = frontier.removeAt(0);
      if (current == destination) break;
      final currentCost = costSoFar[current]!;

      for (final next in map.neighboursOf(current)) {
        final occupant = occupied[next];
        if (occupant != null && occupant.owner != unit.owner) continue;
        if (occupant != null && next != destination) continue;
        final terrainCost = map.terrainDataAt(next).costFor(unit.type.moveKind);
        if (terrainCost == null) continue;

        final newCost = currentCost + terrainCost;
        if (newCost > unit.type.moveRange) continue;
        if (costSoFar.containsKey(next) && costSoFar[next]! <= newCost) {
          continue;
        }
        costSoFar[next] = newCost;
        cameFrom[next] = current;
        frontier.add(next);
      }
    }

    if (!costSoFar.containsKey(destination)) return null;

    final path = <GridPos>[destination];
    var cur = destination;
    while (cur != unit.position) {
      cur = cameFrom[cur]!;
      path.add(cur);
    }
    return path.reversed.toList();
  }
}
