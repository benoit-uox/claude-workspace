import 'package:flutter/material.dart';
import 'game_screen.dart';

/// Simple main menu with a pixel-art style aesthetic.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1A0D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),
              // Title
              const Text(
                'TINY WARS',
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                  shadows: [
                    Shadow(
                      color: Colors.green,
                      offset: Offset(3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Stratégie au tour par tour',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              _MenuButton(
                label: '▶  Nouvelle Partie',
                primary: true,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GameScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _MenuButton(
                label: '?  Comment jouer',
                primary: false,
                onTap: () => _showHelp(context),
              ),
              const Spacer(flex: 2),
              const Text(
                'Art: Kenney.nl — CC0 1.0',
                style: TextStyle(color: Colors.white24, fontSize: 10),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A2A1A),
        title: const Text(
          'Comment jouer',
          style: TextStyle(color: Colors.greenAccent),
        ),
        content: const SingleChildScrollView(
          child: Text(
            '• Appuyez sur une de vos unités (camp Bleu) pour la sélectionner.\n\n'
            '• Les cases bleues indiquent où elle peut se déplacer.\n\n'
            '• Après déplacement, choisissez :\n'
            '  — Attaquer : sélectionnez une unité ennemie à portée (cases rouges).\n'
            '  — Capturer : si l\'unité est infanterie ou mécanisée sur une ville/QG adverse.\n'
            '  — Attendre : termine l\'action sans attaquer.\n'
            '  — Annuler : revient en arrière.\n\n'
            '• Quand toutes vos unités ont agi, appuyez sur "Fin du tour".\n\n'
            '• Victoire : détruisez toutes les unités adverses OU capturez le QG ennemi.\n\n'
            'Unités disponibles :\n'
            '  Infanterie — faible, peut capturer\n'
            '  Mécanisé  — anti-blindé, peut capturer\n'
            '  Éclaireur — rapide, portée de vision élevée\n'
            '  Char       — blindé équilibré\n'
            '  Artillerie — longue portée, ne peut pas attaquer après déplacement\n'
            '  Chasseur  — unité aérienne, traverse tout le terrain',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK', style: TextStyle(color: Colors.greenAccent)),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: primary ? const Color(0xFF2A5A2A) : const Color(0xFF1A2A1A),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: primary
                ? Colors.greenAccent.withValues(alpha: 0.8)
                : Colors.white24,
            width: primary ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primary ? Colors.greenAccent : Colors.white60,
            fontWeight: primary ? FontWeight.bold : FontWeight.normal,
            fontSize: 16,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
