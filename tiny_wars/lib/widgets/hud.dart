import 'package:flutter/material.dart';

import '../models/faction.dart';
import '../models/game_state.dart';
import '../models/terrain.dart';

/// Top HUD bar: current turn indicator, turn number, "End Turn" button.
class HudBar extends StatelessWidget {
  const HudBar({super.key, required this.state, required this.onEndTurn});

  final GameState state;
  final VoidCallback onEndTurn;

  @override
  Widget build(BuildContext context) {
    final isGameOver = state.phase == TurnPhase.gameOver;
    final faction = state.currentTurn;

    return Container(
      color: const Color(0xDD0D1A0D),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          // Coloured faction dot.
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: faction.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isGameOver
                ? 'Victoire ${state.winner?.label ?? "?"} !'
                : 'Tour ${state.turnNumber}  •  Camp ${faction.label}',
            style: TextStyle(
              color: isGameOver ? Colors.yellowAccent : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          _PropertyCount(state: state, faction: Faction.blue),
          const SizedBox(width: 12),
          _PropertyCount(state: state, faction: Faction.red),
          const SizedBox(width: 16),
          if (!isGameOver)
            TextButton(
              onPressed: state.isPlayerTurn ? onEndTurn : null,
              style: TextButton.styleFrom(
                backgroundColor: state.isPlayerTurn
                    ? const Color(0xFF2A5A2A)
                    : Colors.transparent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: BorderSide(
                    color: state.isPlayerTurn
                        ? Colors.greenAccent
                        : Colors.transparent,
                  ),
                ),
              ),
              child: Text(
                state.isPlayerTurn ? 'Fin du tour' : 'IA en cours…',
                style: TextStyle(
                  color: state.isPlayerTurn ? Colors.greenAccent : Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PropertyCount extends StatelessWidget {
  const _PropertyCount({required this.state, required this.faction});

  final GameState state;
  final Faction faction;

  @override
  Widget build(BuildContext context) {
    final map = state.map;
    var count = 0;
    for (final pos in map.allPositions) {
      if (map.ownerAt(pos) == faction) count++;
    }
    return Row(
      children: [
        Icon(
          map.terrainAt(
                        map.headquartersOf(faction) ??
                            map.allPositions.first) ==
                    TerrainType.headquarters
              ? Icons.castle
              : Icons.location_city,
          color: faction.color,
          size: 14,
        ),
        const SizedBox(width: 3),
        Text(
          '$count',
          style: TextStyle(color: faction.color, fontSize: 13),
        ),
      ],
    );
  }
}
