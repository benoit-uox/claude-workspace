import 'package:flutter/material.dart';

import '../models/unit.dart';
import '../models/unit_type.dart';

/// Bottom strip that shows the selected unit's stats and the last
/// combat/capture message.
class UnitInfoPanel extends StatelessWidget {
  const UnitInfoPanel({
    super.key,
    required this.unit,
    required this.message,
  });

  final Unit? unit;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xDD0D1A0D),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (unit != null) _UnitStats(unit: unit!),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              style: const TextStyle(
                color: Colors.yellowAccent,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UnitStats extends StatelessWidget {
  const _UnitStats({required this.unit});

  final Unit unit;

  @override
  Widget build(BuildContext context) {
    final type = unit.type;
    final hpColor = unit.hpFraction > 0.5
        ? Colors.greenAccent
        : unit.hpFraction > 0.25
            ? Colors.orangeAccent
            : Colors.redAccent;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: unit.owner.color.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: unit.owner.color),
          ),
          child: Center(
            child: Text(
              type.name[0],
              style: TextStyle(
                color: unit.owner.color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${unit.owner.label}  •  ${type.name}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'PV: ${unit.displayHp}/10',
                    style: TextStyle(color: hpColor, fontSize: 12),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Mvt: ${type.moveRange}  ',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    type.isIndirect
                        ? 'Portée: ${type.minRange}-${type.maxRange}'
                        : 'Portée: 1',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              _HpBar(fraction: unit.hpFraction, color: hpColor),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _AttackColumn(type: type),
      ],
    );
  }
}

class _HpBar extends StatelessWidget {
  const _HpBar({required this.fraction, required this.color});

  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Container(height: 5, color: Colors.white12),
            Container(
              height: 5,
              width: constraints.maxWidth * fraction,
              color: color,
            ),
          ],
        );
      },
    );
  }
}

class _AttackColumn extends StatelessWidget {
  const _AttackColumn({required this.type});

  final UnitType type;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _AttackRow(label: 'vs Inf', value: type.attackPower[UnitCategory.infantry] ?? 0),
        _AttackRow(label: 'vs Véh', value: type.attackPower[UnitCategory.vehicle] ?? 0),
        _AttackRow(label: 'vs Air', value: type.attackPower[UnitCategory.air] ?? 0),
      ],
    );
  }
}

class _AttackRow extends StatelessWidget {
  const _AttackRow({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: value > 0 ? Colors.white70 : Colors.white30,
          fontSize: 10,
        ),
      ),
    );
  }
}
