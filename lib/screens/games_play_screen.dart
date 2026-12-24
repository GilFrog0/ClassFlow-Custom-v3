import 'package:flutter/material.dart';
import '../models/classflow_models.dart';
import '../utils/theme_helper.dart';
import '../widgets/themed_background.dart';
import 'games_arcade.dart';
import 'games_board.dart';
import 'games_hub_screen.dart';
import 'games_logic.dart';

class GamePlayScreen extends StatelessWidget {
  const GamePlayScreen({
    super.key,
    required this.settings,
    required this.game,
    required this.vsAi,
  });

  final AppSettings settings;
  final GameEntry game;
  final bool vsAi;

  @override
  Widget build(BuildContext context) {
    final p = activePalette(settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    final ts = settings.themeSettings;

    final body = switch (game.id) {
      // Board games (4)
      'chess' => ChessGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'checkers' => CheckersGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'othello' => OthelloGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'battleship' => BattleshipGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      // Arcade duels (5)
      'air_hockey' => AirHockeyGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'pong' => PongGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'tanks' => TanksDuelGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'sumo' => SumoArenaGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'reaction' => ReactionDuelGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      // Logic & cards (4)
      'durak' => DurakGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'gomoku' => GomokuGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'connect4' => Connect4Game(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      'dots' => DotsBoxesGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
      _ => ChessGame(
          vsAi: vsAi,
          accent: p.accent,
          onBg: p.onBg,
          surface: p.surfaceSolid,
        ),
    };

    return ThemedBackground(
      settings: ts,
      palette: p,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            '${game.title} · ${vsAi ? "ИИ" : "2P"}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: p.onBg,
            ),
          ),
        ),
        body: SafeArea(top: false, child: body),
      ),
    );
  }
}
