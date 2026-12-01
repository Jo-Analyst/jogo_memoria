enum GameMode { solo, versusAi, versusPlayer }

extension GameModeLabel on GameMode {
  String get label => switch (this) {
    GameMode.solo => 'Um Jogador',
    GameMode.versusAi => 'Contra a IA',
    GameMode.versusPlayer => 'Dois Jogadores',
  };

  bool get isMultiplayer => this != GameMode.solo;
}
