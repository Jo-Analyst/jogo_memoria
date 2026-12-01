import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../models/game_config.dart';
import '../models/game_mode.dart';
import '../widgets/memory_card.dart';
import '../widgets/score_board.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.config});

  final GameConfig config;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  Timer? _statsTimer;
  bool _endDialogVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController(config: widget.config);
    _controller.addListener(_handleControllerChange);
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_controller.isFinished) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _statsTimer?.cancel();
    _controller.removeListener(_handleControllerChange);
    _controller.dispose();
    super.dispose();
  }

  void _handleControllerChange() {
    if (_controller.isFinished) {
      if (!_endDialogVisible) {
        _endDialogVisible = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _showGameOverDialog();
          }
        });
      }
    } else {
      _endDialogVisible = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.config.mode.label),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reiniciar partida',
            onPressed: _restartGame,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Column(
                    children: [
                      ScoreBoardWidget(
                        players: _controller.players,
                        currentPlayerIndex: _controller.currentPlayerIndex,
                        mode: _controller.mode,
                        isAiTurn: _controller.isAiTurn,
                      ),
                      const SizedBox(height: 8),
                      _GameStatsBar(controller: _controller),
                      const SizedBox(height: 10),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            const spacing = 10.0;
                            final columns = _controller.columns;
                            final rows = _controller.rows;
                            final cardWidth =
                                (constraints.maxWidth -
                                    (columns - 1) * spacing) /
                                columns;
                            final cardHeight =
                                (constraints.maxHeight - (rows - 1) * spacing) /
                                rows;
                            final aspectRatio = cardWidth / cardHeight;

                            return GridView.builder(
                              padding: EdgeInsets.zero,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: spacing,
                                    mainAxisSpacing: spacing,
                                    childAspectRatio: aspectRatio > 0
                                        ? aspectRatio
                                        : 1,
                                  ),
                              itemCount: _controller.cards.length,
                              itemBuilder: (context, index) {
                                final card = _controller.cards[index];
                                return MemoryCardWidget(
                                  key: ValueKey(card.id),
                                  card: card,
                                  enabled: _controller.canInteract,
                                  onTap: () => _controller.selectCard(index),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _restartGame() {
    setState(() => _endDialogVisible = false);
    _controller.restart();
  }

  void _showGameOverDialog() {
    final controller = _controller;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            _dialogIcon(),
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(_resultTitle(), textAlign: TextAlign.center),
          content: _ResultContent(controller: controller),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _restartGame();
              },
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Jogar Novamente'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.home_rounded),
              label: const Text('Voltar ao Menu'),
            ),
          ],
        );
      },
    );
  }

  IconData _dialogIcon() {
    if (!widget.config.mode.isMultiplayer) {
      return Icons.emoji_events_rounded;
    }

    if (_controller.isDraw) {
      return Icons.handshake_rounded;
    }

    return Icons.emoji_events_rounded;
  }

  String _resultTitle() {
    if (!widget.config.mode.isMultiplayer) {
      return 'Parabéns!';
    }

    final winner = _controller.winner;
    if (winner == null) {
      return 'Empate!';
    }

    return '${winner.name} venceu!';
  }
}

class _GameStatsBar extends StatelessWidget {
  const _GameStatsBar({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatPill(
                icon: Icons.touch_app_rounded,
                label: 'Tentativas',
                value: '${controller.attempts}',
                colorScheme: colorScheme,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatPill(
                icon: Icons.timer_rounded,
                label: 'Tempo',
                value: _formatElapsed(controller.elapsed),
                colorScheme: colorScheme,
              ),
            ),
          ],
        ),
        if (controller.isAiThinking) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'A IA está jogando...',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String _formatElapsed(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.colorScheme,
  });

  final IconData icon;
  final String label;
  final String value;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultContent extends StatelessWidget {
  const _ResultContent({required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (controller.mode == GameMode.solo)
          Text(
            'Você encontrou todos os pares. Parabéns pela memória!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          )
        else
          for (final player in controller.players)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      player.name,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${player.score} pares',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'Tentativas: ${controller.attempts}\n'
            'Tempo: ${_formatDuration(controller.elapsed)}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
