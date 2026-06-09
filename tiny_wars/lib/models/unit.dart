import 'faction.dart';
import 'grid_pos.dart';
import 'unit_type.dart';

/// A unit instance on the battlefield.
class Unit {
  final String id;
  final UnitType type;
  final Faction owner;

  GridPos position;
  int hp;
  bool hasMoved;
  bool hasActed;

  /// Progress (0-2) towards capturing the property the unit is standing
  /// on. Reaching 2 (i.e. the property's defense, fixed at 2 here) hands
  /// it over to [owner].
  int captureProgress;

  Unit({
    required this.id,
    required this.type,
    required this.owner,
    required this.position,
    int? hp,
    this.hasMoved = false,
    this.hasActed = false,
    this.captureProgress = 0,
  }) : hp = hp ?? type.maxHp;

  bool get isAlive => hp > 0;

  /// Whether the unit can still do anything this turn.
  bool get canAct => !hasMoved && !hasActed;

  double get hpFraction => hp / type.maxHp;

  /// HP rounded to the nearest 10, as displayed in the classic games.
  int get displayHp => (hp / 10).ceil();

  void resetForNewTurn() {
    hasMoved = false;
    hasActed = false;
    captureProgress = 0;
  }

  Unit copy() => Unit(
        id: id,
        type: type,
        owner: owner,
        position: position,
        hp: hp,
        hasMoved: hasMoved,
        hasActed: hasActed,
        captureProgress: captureProgress,
      );
}
