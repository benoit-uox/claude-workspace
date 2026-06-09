import 'package:flutter/foundation.dart';

import '../game/combat.dart';
import '../game/movement.dart';
import 'faction.dart';
import 'game_map.dart';
import 'grid_pos.dart';
import 'terrain.dart';
import 'unit.dart';
import 'unit_type.dart';

/// What the UI is currently asking the player to do.
enum TurnPhase {
  /// Nothing selected: tap one of your units to start your move.
  idle,

  /// A unit is selected and we're showing where it can move to.
  choosingDestination,

  /// The unit has (virtually) moved to its destination; show the action
  /// menu (Attack / Capture / Wait).
  choosingAction,

  /// Showing valid enemy targets for the selected unit's attack.
  choosingTarget,

  /// The battle is over.
  gameOver,
}

/// The number of consecutive turns a unit must spend capturing a
/// property before it changes hands (kept low for a snappy prototype).
const int captureThreshold = 2;

/// The full mutable state of an ongoing battle: map, units, whose turn it
/// is and what the player is currently doing. Exposed as a [ChangeNotifier]
/// so the UI can simply listen and rebuild.
class GameState extends ChangeNotifier {
  final GameMap map;
  final List<Unit> units;

  Faction currentTurn = Faction.blue;
  int turnNumber = 1;
  TurnPhase phase = TurnPhase.idle;

  Unit? selectedUnit;
  GridPos? _originalPosition;
  GridPos? plannedDestination;
  Map<GridPos, int> reachableTiles = {};
  Set<GridPos> attackableTargets = {};

  Faction? winner;
  String? lastMessage;

  GameState({required this.map, required this.units});

  /// Builds the prototype's single skirmish scenario with a balanced
  /// roster for both sides.
  factory GameState.skirmish() {
    final map = GameMap.skirmish();
    final units = <Unit>[];
    var nextId = 0;
    String id() => 'u${nextId++}';

    void spawn(Faction faction, UnitType type, int x, int y) {
      units.add(Unit(id: id(), type: type, owner: faction, position: GridPos(x, y)));
    }

    // Blue starts in the south-west.
    spawn(Faction.blue, UnitType.infantry, 1, 7);
    spawn(Faction.blue, UnitType.infantry, 2, 7);
    spawn(Faction.blue, UnitType.mech, 3, 8);
    spawn(Faction.blue, UnitType.recon, 1, 6);
    spawn(Faction.blue, UnitType.tank, 3, 6);
    spawn(Faction.blue, UnitType.artillery, 2, 6);
    spawn(Faction.blue, UnitType.fighter, 1, 5);

    // Red starts in the north-east, mirrored.
    spawn(Faction.red, UnitType.infantry, 12, 2);
    spawn(Faction.red, UnitType.infantry, 11, 2);
    spawn(Faction.red, UnitType.mech, 10, 1);
    spawn(Faction.red, UnitType.recon, 12, 3);
    spawn(Faction.red, UnitType.tank, 10, 3);
    spawn(Faction.red, UnitType.artillery, 11, 3);
    spawn(Faction.red, UnitType.fighter, 12, 4);

    return GameState(map: map, units: units);
  }

  // ---------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------

  Unit? unitAt(GridPos pos) {
    for (final u in units) {
      if (u.isAlive && u.position == pos) return u;
    }
    return null;
  }

  List<Unit> unitsOf(Faction faction) =>
      units.where((u) => u.isAlive && u.owner == faction).toList();

  bool get isPlayerTurn => currentTurn == Faction.blue;

  // ---------------------------------------------------------------------
  // Player interaction - tapping tiles drives a small state machine.
  // ---------------------------------------------------------------------

  /// Handles a tap on [pos] coming from the board. Only meaningful during
  /// the human player's turn.
  void tapTile(GridPos pos) {
    if (!isPlayerTurn || phase == TurnPhase.gameOver) return;

    switch (phase) {
      case TurnPhase.idle:
        _trySelect(pos);
        break;
      case TurnPhase.choosingDestination:
        _tryChooseDestination(pos);
        break;
      case TurnPhase.choosingTarget:
        _tryChooseTarget(pos);
        break;
      case TurnPhase.choosingAction:
      case TurnPhase.gameOver:
        break;
    }
  }

  void _trySelect(GridPos pos) {
    final unit = unitAt(pos);
    if (unit == null || unit.owner != currentTurn || !unit.canAct) return;

    selectedUnit = unit;
    _originalPosition = unit.position;
    reachableTiles = MovementRange.reachableTiles(map, unit, units);
    plannedDestination = null;
    attackableTargets = {};
    phase = TurnPhase.choosingDestination;
    lastMessage = null;
    notifyListeners();
  }

  void _tryChooseDestination(GridPos pos) {
    final unit = selectedUnit;
    if (unit == null) return;

    if (!reachableTiles.containsKey(pos)) {
      // Tapping elsewhere cancels the selection (tapping the unit again
      // simply re-confirms its current tile as the destination).
      if (pos == unit.position) {
        _commitMove(unit.position);
      } else {
        _cancelSelection();
      }
      return;
    }
    _commitMove(pos);
  }

  void _commitMove(GridPos destination) {
    final unit = selectedUnit;
    if (unit == null) return;

    plannedDestination = destination;
    unit.position = destination;
    phase = TurnPhase.choosingAction;
    attackableTargets = _computeAttackTargets(unit);
    notifyListeners();
  }

  Set<GridPos> _computeAttackTargets(Unit unit) {
    if (unit.hasActed) return {};
    final targets = <GridPos>{};
    for (final enemy in units) {
      if (!enemy.isAlive || enemy.owner == unit.owner) continue;
      final dist = unit.position.distanceTo(enemy.position);
      if (dist >= unit.type.minRange && dist <= unit.type.maxRange) {
        targets.add(enemy.position);
      }
    }
    return targets;
  }

  /// Whether the currently-selected unit may attack from where it stands
  /// (indirect units cannot act after moving away from their start tile).
  bool get canSelectedUnitAttack {
    final unit = selectedUnit;
    if (unit == null) return false;
    if (unit.type.isIndirect && plannedDestination != unit.position) {
      return false;
    }
    return attackableTargets.isNotEmpty;
  }

  bool get canSelectedUnitCapture {
    final unit = selectedUnit;
    final dest = plannedDestination;
    if (unit == null || dest == null || !unit.type.canCapture) return false;
    final terrain = map.terrainDataAt(dest);
    if (!terrain.isCapturable) return false;
    return map.ownerAt(dest) != unit.owner;
  }

  void chooseAttackAction() {
    if (phase != TurnPhase.choosingAction || !canSelectedUnitAttack) return;
    phase = TurnPhase.choosingTarget;
    notifyListeners();
  }

  void chooseCaptureAction() {
    final unit = selectedUnit;
    if (phase != TurnPhase.choosingAction || unit == null) return;
    if (!canSelectedUnitCapture) return;

    unit.captureProgress += 1;
    if (unit.captureProgress >= captureThreshold) {
      map.setOwner(unit.position, unit.owner);
      lastMessage =
          '${unit.owner.label} a capturé ${map.terrainDataAt(unit.position).name.toLowerCase()} !';
      _checkWinByHeadquarters();
    } else {
      lastMessage = 'Capture en cours (${unit.captureProgress}/$captureThreshold)';
    }
    _finishUnitAction(unit);
  }

  void chooseWaitAction() {
    final unit = selectedUnit;
    if (phase != TurnPhase.choosingAction || unit == null) return;
    _finishUnitAction(unit);
  }

  /// Cancels the in-progress order, putting the unit back where it was -
  /// only available before an attack/capture/wait has been confirmed.
  void cancelOrder() {
    final unit = selectedUnit;
    if (unit == null) return;
    if ((phase == TurnPhase.choosingAction || phase == TurnPhase.choosingTarget) &&
        _originalPosition != null) {
      unit.position = _originalPosition!;
    }
    _cancelSelection();
  }

  void _tryChooseTarget(GridPos pos) {
    final attacker = selectedUnit;
    if (attacker == null) return;
    if (!attackableTargets.contains(pos)) return;

    final defender = unitAt(pos);
    if (defender == null) return;

    final result = Combat.resolve(map, attacker, defender);
    final lines = <String>[];
    lines.add(
        '${attacker.type.name} attaque ${defender.type.name} : -${result.damageToDefender}% PV');
    if (result.counterAttacked) {
      lines.add('Riposte : -${result.damageToAttacker}% PV');
    }
    if (result.defenderDied) lines.add('${defender.type.name} ennemi détruit !');
    if (result.attackerDied) lines.add('${attacker.type.name} détruit !');
    lastMessage = lines.join('\n');

    _checkWinByElimination();
    _finishUnitAction(attacker);
  }

  void _finishUnitAction(Unit unit) {
    unit.hasMoved = true;
    unit.hasActed = true;
    _cancelSelection();
    _checkWinByElimination();
  }

  void _cancelSelection() {
    selectedUnit = null;
    _originalPosition = null;
    plannedDestination = null;
    reachableTiles = {};
    attackableTargets = {};
    if (phase != TurnPhase.gameOver) phase = TurnPhase.idle;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Turn handling
  // ---------------------------------------------------------------------

  void endTurn() {
    if (phase == TurnPhase.gameOver) return;
    _cancelSelection();

    currentTurn = currentTurn.opponent;
    if (currentTurn == Faction.blue) turnNumber += 1;
    for (final u in unitsOf(currentTurn)) {
      u.resetForNewTurn();
    }
    lastMessage = null;
    phase = TurnPhase.idle;
    notifyListeners();

    if (currentTurn == Faction.red) {
      _runAiTurn();
    }
  }

  // ---------------------------------------------------------------------
  // Win conditions
  // ---------------------------------------------------------------------

  void _checkWinByElimination() {
    if (winner != null) return;
    for (final faction in Faction.values) {
      if (unitsOf(faction).isEmpty) {
        _declareWinner(faction.opponent, '${faction.opponent.label} a éliminé toutes les forces adverses !');
        return;
      }
    }
  }

  void _checkWinByHeadquarters() {
    if (winner != null) return;
    for (final faction in Faction.values) {
      if (map.headquartersOf(faction) == null) {
        _declareWinner(faction.opponent,
            'Le QG ${faction.label.toLowerCase()} est tombé : victoire ${faction.opponent.label.toLowerCase()} !');
        return;
      }
    }
  }

  void _declareWinner(Faction who, String message) {
    winner = who;
    phase = TurnPhase.gameOver;
    lastMessage = message;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Very small heuristic AI for the red faction.
  // ---------------------------------------------------------------------

  void _runAiTurn() {
    // Defer so the UI gets a chance to render the "enemy turn" banner
    // before the AI starts moving pieces around.
    Future.delayed(const Duration(milliseconds: 500), _aiStep);
  }

  void _aiStep() {
    if (phase == TurnPhase.gameOver || currentTurn != Faction.red) return;

    final actor = unitsOf(Faction.red).firstWhere(
      (u) => u.canAct,
      orElse: () => Unit(
        id: '-',
        type: UnitType.infantry,
        owner: Faction.red,
        position: const GridPos(-1, -1),
      ),
    );

    if (actor.id == '-') {
      // Nobody left to act: hand control back to the player.
      Future.delayed(const Duration(milliseconds: 300), endTurn);
      return;
    }

    _aiActWith(actor);
    Future.delayed(const Duration(milliseconds: 350), _aiStep);
  }

  void _aiActWith(Unit unit) {
    final reachable = MovementRange.reachableTiles(map, unit, units);
    final enemies = unitsOf(Faction.blue);

    // 1. Look for the best possible attack from any reachable tile.
    GridPos? bestMoveForAttack;
    Unit? bestTarget;
    var bestScore = -1.0;

    for (final entry in reachable.entries) {
      final from = entry.key;
      if (unit.type.isIndirect && from != unit.position) continue;

      for (final enemy in enemies) {
        final dist = from.distanceTo(enemy.position);
        if (dist < unit.type.minRange || dist > unit.type.maxRange) continue;

        final dmgPercent = Combat.previewDamagePercent(map, unit, enemy);
        if (dmgPercent <= 0) continue;
        // Reward finishing blows and good trades; lightly prefer staying put.
        var score = dmgPercent.toDouble();
        if (dmgPercent >= enemy.displayHp * 10) score += 50;
        if (from == unit.position) score += 1;

        if (score > bestScore) {
          bestScore = score;
          bestMoveForAttack = from;
          bestTarget = enemy;
        }
      }
    }

    if (bestMoveForAttack != null && bestTarget != null) {
      unit.position = bestMoveForAttack;
      Combat.resolve(map, unit, bestTarget);
      unit.hasMoved = true;
      unit.hasActed = true;
      _checkWinByElimination();
      notifyListeners();
      return;
    }

    // 2. No attack available: try to capture a reachable, non-owned property.
    if (unit.type.canCapture) {
      for (final entry in reachable.entries) {
        final pos = entry.key;
        final terrain = map.terrainDataAt(pos);
        if (terrain.isCapturable && map.ownerAt(pos) != Faction.red) {
          unit.position = pos;
          unit.captureProgress += 1;
          if (unit.captureProgress >= captureThreshold) {
            map.setOwner(pos, Faction.red);
            _checkWinByHeadquarters();
          }
          unit.hasMoved = true;
          unit.hasActed = true;
          notifyListeners();
          return;
        }
      }
    }

    // 3. Otherwise, advance towards the nearest enemy unit or HQ.
    final goal = _nearestGoalFor(unit, enemies);
    GridPos destination = unit.position;
    if (goal != null) {
      var bestDist = unit.position.distanceTo(goal);
      for (final pos in reachable.keys) {
        final d = pos.distanceTo(goal);
        if (d < bestDist) {
          bestDist = d;
          destination = pos;
        }
      }
    }
    unit.position = destination;
    unit.hasMoved = true;
    unit.hasActed = true;
    notifyListeners();
  }

  GridPos? _nearestGoalFor(Unit unit, List<Unit> enemies) {
    GridPos? nearest;
    var bestDist = 1 << 30;
    for (final enemy in enemies) {
      final d = unit.position.distanceTo(enemy.position);
      if (d < bestDist) {
        bestDist = d;
        nearest = enemy.position;
      }
    }
    final hq = map.headquartersOf(Faction.blue);
    if (hq != null) {
      final d = unit.position.distanceTo(hq);
      if (d < bestDist) nearest = hq;
    }
    return nearest;
  }
}
