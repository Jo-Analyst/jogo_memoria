class Player {
  Player({required this.name});

  final String name;
  int score = 0;

  void addScore() {
    score++;
  }
}
