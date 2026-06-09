import 'faction.dart';
import 'terrain.dart';

/// Broad category a unit belongs to. Used to look up how effective an
/// attacker is against a given target (the classic rock-paper-scissors of
/// Advance Wars, simplified to three buckets).
enum UnitCategory { infantry, vehicle, air }

/// Static definition of a kind of unit (its stats and art). Concrete
/// [Unit] instances on the battlefield reference one of these.
class UnitType {
  final String id;
  final String name;
  final int cost;
  final int maxHp;
  final int moveRange;
  final MoveKind moveKind;
  final UnitCategory category;
  final int minRange;
  final int maxRange;
  final bool canCapture;
  final int vision;

  /// Base damage (out of 100) dealt to a full-health target of each
  /// category, before HP-scaling and terrain defense are applied.
  final Map<UnitCategory, int> attackPower;

  final int blueTileIndex;
  final int redTileIndex;

  const UnitType({
    required this.id,
    required this.name,
    required this.cost,
    required this.maxHp,
    required this.moveRange,
    required this.moveKind,
    required this.category,
    required this.attackPower,
    required this.blueTileIndex,
    required this.redTileIndex,
    this.minRange = 1,
    this.maxRange = 1,
    this.canCapture = false,
    this.vision = 2,
  });

  /// Indirect units (artillery...) can only fire from a distance and may
  /// not move and attack on the same turn.
  bool get isIndirect => minRange > 1;

  int tileIndexFor(Faction faction) =>
      faction == Faction.blue ? blueTileIndex : redTileIndex;

  static const infantry = UnitType(
    id: 'infantry',
    name: 'Infanterie',
    cost: 1000,
    maxHp: 100,
    moveRange: 3,
    moveKind: MoveKind.foot,
    category: UnitCategory.infantry,
    canCapture: true,
    vision: 2,
    attackPower: {
      UnitCategory.infantry: 55,
      UnitCategory.vehicle: 15,
      UnitCategory.air: 0,
    },
    blueTileIndex: 141,
    redTileIndex: 159,
  );

  static const mech = UnitType(
    id: 'mech',
    name: 'Mécanisé',
    cost: 3000,
    maxHp: 100,
    moveRange: 2,
    moveKind: MoveKind.foot,
    category: UnitCategory.infantry,
    canCapture: true,
    vision: 2,
    attackPower: {
      UnitCategory.infantry: 65,
      UnitCategory.vehicle: 55,
      UnitCategory.air: 5,
    },
    blueTileIndex: 142,
    redTileIndex: 160,
  );

  static const recon = UnitType(
    id: 'recon',
    name: 'Éclaireur',
    cost: 4000,
    maxHp: 100,
    moveRange: 6,
    moveKind: MoveKind.wheels,
    category: UnitCategory.vehicle,
    vision: 5,
    attackPower: {
      UnitCategory.infantry: 35,
      UnitCategory.vehicle: 12,
      UnitCategory.air: 0,
    },
    blueTileIndex: 131,
    redTileIndex: 149,
  );

  static const tank = UnitType(
    id: 'tank',
    name: 'Char',
    cost: 7000,
    maxHp: 100,
    moveRange: 5,
    moveKind: MoveKind.treads,
    category: UnitCategory.vehicle,
    vision: 3,
    attackPower: {
      UnitCategory.infantry: 75,
      UnitCategory.vehicle: 55,
      UnitCategory.air: 15,
    },
    blueTileIndex: 133,
    redTileIndex: 151,
  );

  static const artillery = UnitType(
    id: 'artillery',
    name: 'Artillerie',
    cost: 6000,
    maxHp: 100,
    moveRange: 4,
    moveKind: MoveKind.treads,
    category: UnitCategory.vehicle,
    minRange: 2,
    maxRange: 3,
    vision: 1,
    attackPower: {
      UnitCategory.infantry: 85,
      UnitCategory.vehicle: 70,
      UnitCategory.air: 0,
    },
    blueTileIndex: 135,
    redTileIndex: 153,
  );

  static const fighter = UnitType(
    id: 'fighter',
    name: 'Chasseur',
    cost: 9000,
    maxHp: 100,
    moveRange: 7,
    moveKind: MoveKind.air,
    category: UnitCategory.air,
    vision: 4,
    attackPower: {
      UnitCategory.infantry: 65,
      UnitCategory.vehicle: 45,
      UnitCategory.air: 95,
    },
    blueTileIndex: 136,
    redTileIndex: 154,
  );

  static const List<UnitType> roster = [
    infantry,
    mech,
    recon,
    tank,
    artillery,
    fighter,
  ];
}
