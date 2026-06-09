import 'package:flutter/material.dart';
import '../models/game_state.dart';

/// The three-button overlay shown after a unit is moved, before committing
/// to an action (Attack / Capture / Wait).
class ActionMenu extends StatelessWidget {
  const ActionMenu({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final canAttack = state.canSelectedUnitAttack;
    final canCapture = state.canSelectedUnitCapture;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xDD1A2A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ActionButton(
            label: '⚔  Attaquer',
            enabled: canAttack,
            color: const Color(0xFFE0533D),
            onTap: () => state.chooseAttackAction(),
          ),
          const SizedBox(height: 4),
          _ActionButton(
            label: '🏳  Capturer',
            enabled: canCapture,
            color: const Color(0xFFE0B03D),
            onTap: () => state.chooseCaptureAction(),
          ),
          const SizedBox(height: 4),
          _ActionButton(
            label: '⏳  Attendre',
            enabled: true,
            color: const Color(0xFF4A7A4A),
            onTap: () => state.chooseWaitAction(),
          ),
          const SizedBox(height: 4),
          _ActionButton(
            label: '✖  Annuler',
            enabled: true,
            color: const Color(0xFF555555),
            onTap: () => state.cancelOrder(),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: enabled ? color : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: enabled ? Colors.white : Colors.grey.shade600,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
