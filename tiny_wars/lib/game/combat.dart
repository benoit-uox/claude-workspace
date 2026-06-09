import 'dart:math';

import '../models/game_map.dart';
import '../models/unit.dart';

/// Result of a single attack, including a possible counterattack.
class CombatResult {
  final int damageToDefender;
  final int damageToAttacker;
  final bool defenderDied;
  final bool attackerDied;
  final bool counterAttacked;

  const CombatResult({
    required this.damageToDefender,
    required this.damageToAttacker,
    required this.defenderDied,
    required this.attackerDied,
    required this.counterAttacked,
  });
}

/// Damage calculation, deliberately close to Advance Wars' formula but
/// simplified: damage scales with the attacker's remaining HP and is
/// mitigated by the defender's terrain cover.
class Combat {
  static int _damage(GameMap map, Unit attacker, Unit defender) {
    final base = attacker.type.attackPower[defender.type.category] ?? 0;
    if (base == 0) return 0;
    final attackerStrength = attacker.hpFraction;
    final defenseStars = map.terrainDataAt(defender.position).defenseStars;
    final mitigation = 1 - (defenseStars * 0.1);
    final raw = base * attackerStrength * mitigation;
    return raw.clamp(0, defender.hp).round();
  }

  /// Resolves [attacker] hitting [defender]. Mutates both units' HP.
  /// A counterattack happens if the defender survives, the engagement is
  /// at melee range (distance 1) and the defender can actually retaliate
  /// against the attacker's category (indirect units such as artillery
  /// never counter).
  static CombatResult resolve(GameMap map, Unit attacker, Unit defender) {
    final dmgToDefender = _damage(map, attacker, defender);
    defender.hp = max(0, defender.hp - dmgToDefender);
    final defenderDied = !defender.isAlive;

    var dmgToAttacker = 0;
    var attackerDied = false;
    var countered = false;

    final distance = attacker.position.distanceTo(defender.position);
    final canCounter = !defenderDied &&
        distance == 1 &&
        !defender.type.isIndirect &&
        (defender.type.attackPower[attacker.type.category] ?? 0) > 0;

    if (canCounter) {
      countered = true;
      dmgToAttacker = _damage(map, defender, attacker);
      attacker.hp = max(0, attacker.hp - dmgToAttacker);
      attackerDied = !attacker.isAlive;
    }

    return CombatResult(
      damageToDefender: dmgToDefender,
      damageToAttacker: dmgToAttacker,
      defenderDied: defenderDied,
      attackerDied: attackerDied,
      counterAttacked: countered,
    );
  }

  /// Estimated damage % an attacker would deal to a defender, used to
  /// preview combat for the player before committing to an attack.
  static int previewDamagePercent(GameMap map, Unit attacker, Unit defender) {
    final dmg = _damage(map, attacker, defender);
    return ((dmg / defender.type.maxHp) * 100).round().clamp(0, 100);
  }
}
