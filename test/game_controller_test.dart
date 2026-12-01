import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_memoria/controllers/game_controller.dart';
import 'package:jogo_memoria/models/game_config.dart';
import 'package:jogo_memoria/models/game_mode.dart';
import 'package:jogo_memoria/models/game_status.dart';

void main() {
  group('GameConfig', () {
    test('aplica nomes padrão e identifica o oponente da IA', () {
      final aiConfig = GameConfig(
        mode: GameMode.versusAi,
        playerOneName: '  Ana  ',
        playerTwoName: 'Nome ignorado',
      );

      expect(aiConfig.playerOneName, 'Ana');
      expect(aiConfig.playerTwoName, 'Computador');
      expect(aiConfig.participantNames, ['Ana', 'Computador']);

      final playerConfig = GameConfig(
        mode: GameMode.versusPlayer,
        playerOneName: '',
        playerTwoName: '   ',
      );

      expect(playerConfig.playerOneName, 'Jogador 1');
      expect(playerConfig.playerTwoName, 'Jogador 2');
    });
  });

  group('GameController', () {
    test('gera um tabuleiro com todos os pares duplicados', () {
      final controller = GameController(
        config: GameConfig(mode: GameMode.solo),
      );
      addTearDown(controller.dispose);

      expect(controller.cards, hasLength(16));
      expect(controller.cards.where((card) => card.isFaceDown), hasLength(16));

      for (var pairId = 0; pairId < controller.pairCount; pairId++) {
        expect(
          controller.cards.where((card) => card.pairId == pairId),
          hasLength(2),
        );
      }
    });

    test('registra acerto, pontuação e mantém cartas encontradas', () async {
      final controller = GameController(
        config: GameConfig(mode: GameMode.solo),
      );
      addTearDown(controller.dispose);

      final pairIndices = controller.cards
          .asMap()
          .entries
          .where((entry) => entry.value.pairId == 0)
          .map((entry) => entry.key)
          .toList();

      controller.selectCard(pairIndices[0]);
      controller.selectCard(pairIndices[1]);

      expect(controller.status, GameStatus.comparing);
      expect(controller.attempts, 1);
      expect(controller.canInteract, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 950));

      expect(controller.status, GameStatus.playing);
      expect(controller.players.single.score, 1);
      expect(controller.cards[pairIndices[0]].isMatched, isTrue);
      expect(controller.cards[pairIndices[1]].isMatched, isTrue);
    });

    test('alterna o turno no modo dois jogadores após erro', () async {
      final controller = GameController(
        config: GameConfig(mode: GameMode.versusPlayer),
      );
      addTearDown(controller.dispose);

      final firstPairId = controller.cards.first.pairId;
      final firstIndex = controller.cards.indexWhere(
        (card) => card.pairId == firstPairId,
      );
      final secondIndex = controller.cards.indexWhere(
        (card) => card.pairId != firstPairId,
      );

      controller.selectCard(firstIndex);
      controller.selectCard(secondIndex);
      await Future<void>.delayed(const Duration(milliseconds: 950));

      expect(controller.currentPlayerIndex, 1);
      expect(controller.players[0].score, 0);
      expect(controller.players[1].score, 0);
      expect(controller.cards[firstIndex].isFaceDown, isTrue);
      expect(controller.cards[secondIndex].isFaceDown, isTrue);
    });

    test('mantém a vez após encontrar um par no modo dois jogadores', () async {
      final controller = GameController(
        config: GameConfig(mode: GameMode.versusPlayer),
      );
      addTearDown(controller.dispose);

      final pairIndices = controller.cards
          .asMap()
          .entries
          .where((entry) => entry.value.pairId == 0)
          .map((entry) => entry.key)
          .toList();

      controller.selectCard(pairIndices[0]);
      controller.selectCard(pairIndices[1]);
      await Future<void>.delayed(const Duration(milliseconds: 950));

      expect(controller.currentPlayerIndex, 0);
      expect(controller.players[0].score, 1);
      expect(controller.players[1].score, 0);
      expect(controller.canInteract, isTrue);
    });

    test('bloqueia o jogador e agenda a IA após uma tentativa', () async {
      final controller = GameController(
        config: GameConfig(mode: GameMode.versusAi),
      );
      addTearDown(controller.dispose);

      final firstPairId = controller.cards.first.pairId;
      final firstIndex = controller.cards.indexWhere(
        (card) => card.pairId == firstPairId,
      );
      final secondIndex = controller.cards.indexWhere(
        (card) => card.pairId != firstPairId,
      );

      controller.selectCard(firstIndex);
      controller.selectCard(secondIndex);
      await Future<void>.delayed(const Duration(milliseconds: 950));

      expect(controller.currentPlayerIndex, 1);
      expect(controller.isAiTurn, isTrue);
      expect(controller.isAiThinking, isTrue);
      expect(controller.canInteract, isFalse);
    });
  });
}
