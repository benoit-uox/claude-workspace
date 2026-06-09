import 'package:flutter/material.dart';

import '../models/game_state.dart';
import '../models/terrain.dart';
import '../widgets/action_menu.dart';
import '../widgets/game_board.dart';
import '../widgets/hud.dart';
import '../widgets/tile_cache.dart';
import '../widgets/unit_info_panel.dart';

/// Root screen for an active battle.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameState _state;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _state = GameState.skirmish();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    await TileCache.instance.load();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0D1A0D),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.greenAccent),
              SizedBox(height: 16),
              Text('Chargement…', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, _) => _buildGameUi(context),
        ),
      ),
    );
  }

  Widget _buildGameUi(BuildContext context) {
    final isActionMenu = _state.phase == TurnPhase.choosingAction;
    final isGameOver = _state.phase == TurnPhase.gameOver;

    return Stack(
      children: [
        Column(
          children: [
            HudBar(state: _state, onEndTurn: _state.endTurn),
            Expanded(
              child: GameBoard(state: _state),
            ),
            UnitInfoPanel(
              unit: _state.selectedUnit,
              message: _state.lastMessage,
            ),
          ],
        ),

        // Action-choice overlay (centred on screen).
        if (isActionMenu)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _state.cancelOrder,
              child: Align(
                alignment: Alignment.center,
                child: GestureDetector(
                  onTap: () {}, // absorb taps on the menu itself
                  child: ActionMenu(state: _state),
                ),
              ),
            ),
          ),

        // Enemy-turn dark-glass banner.
        if (!_state.isPlayerTurn && !isGameOver)
          const Positioned(
            top: 56,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: _EnemyBanner(),
              ),
            ),
          ),

        // Game-over overlay.
        if (isGameOver)
          Positioned.fill(
            child: _GameOverOverlay(
              message: _state.lastMessage ?? '',
              onRestart: _restart,
              onMenu: _goToMenu,
            ),
          ),
      ],
    );
  }

  void _restart() {
    setState(() {
      _state.dispose();
    });
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  void _goToMenu() => Navigator.of(context).pop();
}

class _EnemyBanner extends StatelessWidget {
  const _EnemyBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xCCE0533D),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        '⚔  Tour de l\'adversaire…',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.message,
    required this.onRestart,
    required this.onMenu,
  });

  final String message;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xCC000000),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.6), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '★  Fin de bataille  ★',
                style: TextStyle(
                  color: Colors.yellowAccent,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: onRestart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2A5A2A),
                    ),
                    child: const Text('Rejouer', style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: onMenu,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3A3A3A),
                    ),
                    child: const Text('Menu', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
