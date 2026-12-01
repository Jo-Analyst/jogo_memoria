import 'package:flutter/material.dart';

import '../models/game_mode.dart';
import '../models/player.dart';

class ScoreBoardWidget extends StatelessWidget {
  const ScoreBoardWidget({
    super.key,
    required this.players,
    required this.currentPlayerIndex,
    required this.mode,
    required this.isAiTurn,
  });

  final List<Player> players;
  final int currentPlayerIndex;
  final GameMode mode;
  final bool isAiTurn;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var index = 0; index < players.length; index++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == players.length - 1 ? 0 : 10,
              ),
              child: _PlayerScoreCard(
                player: players[index],
                isCurrentTurn:
                    mode.isMultiplayer && index == currentPlayerIndex,
                isAiPlayer: isAiTurn && index == currentPlayerIndex,
                colorScheme: colorScheme,
              ),
            ),
          ),
      ],
    );
  }
}

class _PlayerScoreCard extends StatelessWidget {
  const _PlayerScoreCard({
    required this.player,
    required this.isCurrentTurn,
    required this.isAiPlayer,
    required this.colorScheme,
  });

  final Player player;
  final bool isCurrentTurn;
  final bool isAiPlayer;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentTurn
            ? colorScheme.primaryContainer
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCurrentTurn
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: isCurrentTurn ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isAiPlayer ? Icons.smart_toy_rounded : Icons.person_rounded,
                size: 18,
                color: isCurrentTurn
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (isCurrentTurn)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Vez',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${player.score}',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: isCurrentTurn
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  'pares',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
