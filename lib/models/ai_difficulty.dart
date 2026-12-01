enum AiDifficulty { easy, normal, hard }

extension AiDifficultyLabel on AiDifficulty {
  String get label => switch (this) {
    AiDifficulty.easy => 'Fácil',
    AiDifficulty.normal => 'Normal',
    AiDifficulty.hard => 'Difícil',
  };

  double get memoryAccuracy => switch (this) {
    AiDifficulty.easy => 0.55,
    AiDifficulty.normal => 0.8,
    AiDifficulty.hard => 0.95,
  };
}
