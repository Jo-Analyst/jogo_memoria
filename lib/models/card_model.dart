class CardModel {
  CardModel({required this.id, required this.pairId, required this.symbol});

  final int id;
  final int pairId;
  final String symbol;
  bool isFaceUp = false;
  bool isMatched = false;

  bool get isFaceDown => !isFaceUp && !isMatched;
}
