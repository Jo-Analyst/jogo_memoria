import 'package:flutter/material.dart';

import '../models/card_model.dart';

class MemoryCardWidget extends StatefulWidget {
  const MemoryCardWidget({
    super.key,
    required this.card,
    required this.enabled,
    required this.onTap,
  });

  final CardModel card;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<MemoryCardWidget> createState() => _MemoryCardWidgetState();
}

class _MemoryCardWidgetState extends State<MemoryCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  late bool _isFaceUp;

  @override
  void initState() {
    super.initState();
    _isFaceUp = widget.card.isFaceUp;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: _isFaceUp ? 1 : 0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant MemoryCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final isFaceUp = widget.card.isFaceUp;
    if (_isFaceUp != isFaceUp) {
      _isFaceUp = isFaceUp;
      if (isFaceUp) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final canTap = widget.enabled && !widget.card.isMatched;

    return GestureDetector(
      onTap: canTap ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final progress = _animation.value;
          final scaleX = (2 * progress - 1).abs().clamp(0.12, 1.0);
          final showFront = progress >= 0.5;

          return Opacity(
            opacity: widget.card.isMatched || widget.enabled ? 1 : 0.72,
            child: Transform.scale(
              scaleX: scaleX,
              child: showFront
                  ? _buildFront(colorScheme)
                  : _buildBack(colorScheme),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBack(ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary,
            Color.lerp(colorScheme.primary, Colors.black, 0.25)!,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          Icons.auto_awesome_rounded,
          color: Colors.white.withValues(alpha: 0.9),
          size: 30,
        ),
      ),
    );
  }

  Widget _buildFront(ColorScheme colorScheme) {
    final isMatched = widget.card.isMatched;

    return Container(
      decoration: BoxDecoration(
        color: isMatched ? colorScheme.primaryContainer : colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isMatched ? colorScheme.primary : colorScheme.outlineVariant,
          width: isMatched ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shortestSide = constraints.maxWidth < constraints.maxHeight
              ? constraints.maxWidth
              : constraints.maxHeight;

          return Stack(
            children: [
              Center(
                child: Text(
                  widget.card.symbol,
                  style: TextStyle(fontSize: shortestSide * 0.42),
                ),
              ),
              if (isMatched)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: colorScheme.primary,
                    size: shortestSide * 0.22,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
