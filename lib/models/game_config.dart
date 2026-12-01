import 'ai_difficulty.dart';
import 'game_mode.dart';

class GameConfig {
  GameConfig._({
    required this.mode,
    required this.playerOneName,
    required this.playerTwoName,
    required this.rows,
    required this.columns,
    required this.aiDifficulty,
  });

  factory GameConfig({
    required GameMode mode,
    String playerOneName = 'Jogador 1',
    String? playerTwoName,
    int rows = 4,
    int columns = 4,
    AiDifficulty aiDifficulty = AiDifficulty.normal,
  }) {
    assert(rows > 0, 'O número de linhas deve ser maior que zero.');
    assert(columns > 0, 'O número de colunas deve ser maior que zero.');
    assert(
      (rows * columns) % 2 == 0,
      'O tabuleiro deve conter um número par de cartas.',
    );

    final resolvedPlayerTwoName = switch (mode) {
      GameMode.solo => 'Jogador 2',
      GameMode.versusAi => 'Computador',
      GameMode.versusPlayer => _cleanPlayerName(playerTwoName, 'Jogador 2'),
    };

    return GameConfig._(
      mode: mode,
      playerOneName: _cleanPlayerName(playerOneName, 'Jogador 1'),
      playerTwoName: resolvedPlayerTwoName,
      rows: rows,
      columns: columns,
      aiDifficulty: aiDifficulty,
    );
  }

  final GameMode mode;
  final String playerOneName;
  final String playerTwoName;
  final int rows;
  final int columns;
  final AiDifficulty aiDifficulty;

  int get cardCount => rows * columns;
  int get pairCount => cardCount ~/ 2;

  List<String> get participantNames => switch (mode) {
    GameMode.solo => [playerOneName],
    _ => [playerOneName, playerTwoName],
  };
}

String _cleanPlayerName(String? name, String fallback) {
  final trimmedName = name?.trim() ?? '';
  return trimmedName.isEmpty ? fallback : trimmedName;
}
