import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/ai_difficulty.dart';
import '../models/card_model.dart';
import '../models/game_config.dart';
import '../models/game_mode.dart';
import '../models/game_status.dart';
import '../models/player.dart';

class GameController extends ChangeNotifier {
  GameController({required this.config, Random? random})
    : _random = random ?? Random() {
    players = config.participantNames
        .map((name) => Player(name: name))
        .toList(growable: false);
    _resetState();
  }

  static const List<String> _symbols = [
    '🐶',
    '🐱',
    '🐰',
    '🦊',
    '🐻',
    '🐼',
    '🐨',
    '🐯',
    '🦁',
    '🐮',
    '🐷',
    '🐸',
  ];

  static const Duration _comparisonDuration = Duration(milliseconds: 900);
  static const Duration _aiFirstMoveDelay = Duration(milliseconds: 700);
  static const Duration _aiSecondMoveDelay = Duration(milliseconds: 800);

  final GameConfig config;
  final Random _random;
  final Stopwatch _stopwatch = Stopwatch();

  late final List<Player> players;
  late List<CardModel> _cards;

  final Map<int, int> _memory = <int, int>{};
  Timer? _resolutionTimer;
  Timer? _aiTimer;

  GameStatus _status = GameStatus.playing;
  int _currentPlayerIndex = 0;
  int _firstSelectedIndex = -1;
  int _secondSelectedIndex = -1;
  int _attempts = 0;
  bool _isComparing = false;
  bool _aiTurnActive = false;
  bool _isDisposed = false;

  GameMode get mode => config.mode;
  AiDifficulty get aiDifficulty => config.aiDifficulty;
  int get rows => config.rows;
  int get columns => config.columns;
  int get cardCount => config.cardCount;
  int get pairCount => config.pairCount;
  GameStatus get status => _status;
  int get currentPlayerIndex => _currentPlayerIndex;
  int get attempts => _attempts;
  Duration get elapsed => _stopwatch.elapsed;
  bool get isFinished => _status == GameStatus.finished;
  bool get hasSelection => _firstSelectedIndex >= 0;

  List<CardModel> get cards => _cards;

  Player get currentPlayer => players[_currentPlayerIndex];

  bool get isAiTurn => mode == GameMode.versusAi && _currentPlayerIndex == 1;

  bool get isAiThinking => isAiTurn && _status == GameStatus.playing;

  bool get canInteract =>
      _status == GameStatus.playing &&
      !_isComparing &&
      !isAiTurn &&
      !_aiTurnActive;

  Player? get winner {
    if (_status != GameStatus.finished || !mode.isMultiplayer) {
      return null;
    }

    final firstPlayer = players[0];
    final secondPlayer = players[1];
    if (firstPlayer.score == secondPlayer.score) {
      return null;
    }

    return firstPlayer.score > secondPlayer.score ? firstPlayer : secondPlayer;
  }

  bool get isDraw =>
      _status == GameStatus.finished && mode.isMultiplayer && winner == null;

  void selectCard(int index) {
    if (!canInteract) {
      return;
    }

    _flipCard(index);
  }

  void restart() {
    _cancelTimers();
    _resetState();

    for (final player in players) {
      player.score = 0;
    }

    _currentPlayerIndex = 0;
    notifyListeners();
  }

  void _resetState() {
    _buildDeck();
    _memory.clear();
    _status = GameStatus.playing;
    _currentPlayerIndex = 0;
    _firstSelectedIndex = -1;
    _secondSelectedIndex = -1;
    _attempts = 0;
    _isComparing = false;
    _aiTurnActive = false;
    _stopwatch
      ..stop()
      ..reset();
  }

  void _buildDeck() {
    assert(
      pairCount <= _symbols.length,
      'O tabuleiro possui mais pares do que símbolos disponíveis.',
    );

    final pairIds = List<int>.generate(pairCount, (index) => index);
    final shuffledPairIds = <int>[...pairIds, ...pairIds]..shuffle(_random);

    _cards = shuffledPairIds
        .asMap()
        .entries
        .map(
          (entry) => CardModel(
            id: entry.key,
            pairId: entry.value,
            symbol: _symbols[entry.value],
          ),
        )
        .toList(growable: false);
  }

  bool _flipCard(int index) {
    if (_isDisposed ||
        _status != GameStatus.playing ||
        _isComparing ||
        index < 0 ||
        index >= _cards.length) {
      return false;
    }

    final card = _cards[index];
    if (!card.isFaceDown) {
      return false;
    }

    _ensureStopwatchStarted();
    card.isFaceUp = true;
    _memory[index] = card.pairId;
    notifyListeners();

    if (_firstSelectedIndex == -1) {
      _firstSelectedIndex = index;
      return true;
    }

    if (index == _firstSelectedIndex) {
      return false;
    }

    _secondSelectedIndex = index;
    _isComparing = true;
    _status = GameStatus.comparing;
    _attempts++;
    notifyListeners();

    _resolutionTimer?.cancel();
    _resolutionTimer = Timer(_comparisonDuration, _resolveComparison);
    return true;
  }

  void _resolveComparison() {
    if (_isDisposed || _status != GameStatus.comparing) {
      return;
    }

    final firstIndex = _firstSelectedIndex;
    final secondIndex = _secondSelectedIndex;
    if (firstIndex < 0 || secondIndex < 0) {
      _resetSelection();
      _status = GameStatus.playing;
      notifyListeners();
      return;
    }

    final firstCard = _cards[firstIndex];
    final secondCard = _cards[secondIndex];

    if (firstCard.pairId == secondCard.pairId) {
      firstCard
        ..isFaceUp = true
        ..isMatched = true;
      secondCard
        ..isFaceUp = true
        ..isMatched = true;
      currentPlayer.addScore();

      _resetSelection();
      _aiTurnActive = false;

      if (_cards.every((card) => card.isMatched)) {
        _status = GameStatus.finished;
        _stopwatch.stop();
      } else {
        _status = GameStatus.playing;
        _queueAiTurn();
      }
    } else {
      firstCard.isFaceUp = false;
      secondCard.isFaceUp = false;

      _resetSelection();
      _aiTurnActive = false;
      _status = GameStatus.playing;
      _advanceTurn();
      _queueAiTurn();
    }

    notifyListeners();
  }

  void _resetSelection() {
    _firstSelectedIndex = -1;
    _secondSelectedIndex = -1;
    _isComparing = false;
  }

  void _advanceTurn() {
    if (mode == GameMode.solo) {
      return;
    }

    _currentPlayerIndex = (_currentPlayerIndex + 1) % players.length;
  }

  void _queueAiTurn() {
    if (_isDisposed ||
        mode != GameMode.versusAi ||
        _currentPlayerIndex != 1 ||
        _status != GameStatus.playing) {
      return;
    }

    _aiTurnActive = true;
    _aiTimer?.cancel();
    _aiTimer = Timer(_aiFirstMoveDelay, _performAiFirstMove);
  }

  void _performAiFirstMove() {
    if (!_canAiAct) {
      return;
    }

    var selected = false;
    for (var attempt = 0; attempt < _cards.length && !selected; attempt++) {
      final candidate = _chooseAiFirstCard();
      if (candidate >= 0) {
        selected = _flipCard(candidate);
      }
    }

    if (!selected) {
      _passAiTurn();
      return;
    }

    _aiTimer?.cancel();
    _aiTimer = Timer(_aiSecondMoveDelay, _performAiSecondMove);
  }

  void _performAiSecondMove() {
    if (!_canAiAct || _firstSelectedIndex < 0) {
      return;
    }

    var selected = false;
    for (var attempt = 0; attempt < _cards.length && !selected; attempt++) {
      final candidate = _chooseAiSecondCard(_firstSelectedIndex);
      if (candidate >= 0) {
        selected = _flipCard(candidate);
      }
    }

    if (!selected) {
      _passAiTurn();
    }
  }

  bool get _canAiAct =>
      !_isDisposed &&
      _aiTurnActive &&
      isAiTurn &&
      _status == GameStatus.playing &&
      !_isComparing;

  void _passAiTurn() {
    if (_firstSelectedIndex >= 0) {
      _cards[_firstSelectedIndex].isFaceUp = false;
    }

    _resetSelection();
    _aiTurnActive = false;
    _status = GameStatus.playing;
    _advanceTurn();
    _queueAiTurn();
    notifyListeners();
  }

  int _chooseAiFirstCard() {
    final knownPairs = _knownPairs();
    final memoryAccuracy = config.aiDifficulty.memoryAccuracy;

    if (knownPairs.isNotEmpty && _random.nextDouble() < memoryAccuracy) {
      final pair = knownPairs[_random.nextInt(knownPairs.length)];
      return pair[_random.nextBool() ? 0 : 1];
    }

    return _randomFaceDownIndex();
  }

  int _chooseAiSecondCard(int firstIndex) {
    final knownMate = _knownMateFor(firstIndex);
    final memoryAccuracy = config.aiDifficulty.memoryAccuracy;

    if (knownMate >= 0 && _random.nextDouble() < memoryAccuracy) {
      return knownMate;
    }

    return _randomFaceDownIndex(exclude: firstIndex);
  }

  List<List<int>> _knownPairs() {
    final positionsByPairId = <int, List<int>>{};

    for (var index = 0; index < _cards.length; index++) {
      final card = _cards[index];
      if (!card.isFaceDown || !_memory.containsKey(index)) {
        continue;
      }

      positionsByPairId.putIfAbsent(card.pairId, () => <int>[]).add(index);
    }

    return positionsByPairId.values
        .where((positions) => positions.length >= 2)
        .toList(growable: false);
  }

  int _knownMateFor(int index) {
    final pairId = _cards[index].pairId;

    for (var candidate = 0; candidate < _cards.length; candidate++) {
      if (candidate == index) {
        continue;
      }

      final card = _cards[candidate];
      if (card.pairId == pairId &&
          card.isFaceDown &&
          _memory.containsKey(candidate)) {
        return candidate;
      }
    }

    return -1;
  }

  int _randomFaceDownIndex({int exclude = -1}) {
    final candidates = <int>[];

    for (var index = 0; index < _cards.length; index++) {
      if (index != exclude && _cards[index].isFaceDown) {
        candidates.add(index);
      }
    }

    if (candidates.isEmpty) {
      return -1;
    }

    return candidates[_random.nextInt(candidates.length)];
  }

  void _ensureStopwatchStarted() {
    if (!_stopwatch.isRunning) {
      _stopwatch.start();
    }
  }

  void _cancelTimers() {
    _resolutionTimer?.cancel();
    _aiTimer?.cancel();
    _resolutionTimer = null;
    _aiTimer = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelTimers();
    super.dispose();
  }
}
