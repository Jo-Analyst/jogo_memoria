import 'package:flutter/material.dart';

import '../models/ai_difficulty.dart';
import '../models/game_config.dart';
import '../models/game_mode.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _playerOneController = TextEditingController();
  final TextEditingController _playerTwoController = TextEditingController();

  GameMode _mode = GameMode.solo;
  int _columns = 4;
  AiDifficulty _aiDifficulty = AiDifficulty.normal;

  @override
  void dispose() {
    _playerOneController.dispose();
    _playerTwoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 18),
                Icon(
                  Icons.psychology_rounded,
                  size: 72,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Jogo da Memória',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Encontre todos os pares no menor tempo possível.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 30),
                _sectionTitle('Aparência'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Sistema'),
                        icon: Icon(Icons.brightness_auto),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Claro'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Escuro'),
                        icon: Icon(Icons.dark_mode),
                      ),
                    ],
                    selected: {widget.themeMode},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        widget.onThemeModeChanged?.call(selection.first);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle('Modo de jogo'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<GameMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: GameMode.solo,
                        label: Text('Solo'),
                        icon: Icon(Icons.person_rounded),
                      ),
                      ButtonSegment(
                        value: GameMode.versusAi,
                        label: Text('Contra a IA'),
                        icon: Icon(Icons.smart_toy_rounded),
                      ),
                      ButtonSegment(
                        value: GameMode.versusPlayer,
                        label: Text('2 Jogadores'),
                        icon: Icon(Icons.groups_rounded),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        setState(() => _mode = selection.first);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _sectionTitle('Jogadores'),
                const SizedBox(height: 10),
                TextField(
                  controller: _playerOneController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Nome do Jogador 1',
                    hintText: 'Jogador 1',
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_mode == GameMode.versusPlayer)
                  TextField(
                    controller: _playerTwoController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nome do Jogador 2',
                      hintText: 'Jogador 2',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  )
                else if (_mode == GameMode.versusAi)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.smart_toy_rounded,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Oponente: Computador',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                _sectionTitle('Tabuleiro'),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: 4,
                        label: Text('4 × 4'),
                        icon: Icon(Icons.grid_4x4_rounded),
                      ),
                      ButtonSegment(
                        value: 5,
                        label: Text('4 × 5'),
                        icon: Icon(Icons.grid_on_rounded),
                      ),
                    ],
                    selected: {_columns},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        setState(() => _columns = selection.first);
                      }
                    },
                  ),
                ),
                if (_mode == GameMode.versusAi) ...[
                  const SizedBox(height: 24),
                  _sectionTitle('Memória da IA'),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<AiDifficulty>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: AiDifficulty.easy,
                          label: Text('Fácil'),
                        ),
                        ButtonSegment(
                          value: AiDifficulty.normal,
                          label: Text('Normal'),
                        ),
                        ButtonSegment(
                          value: AiDifficulty.hard,
                          label: Text('Difícil'),
                        ),
                      ],
                      selected: {_aiDifficulty},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          setState(() => _aiDifficulty = selection.first);
                        }
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: _startGame,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Começar partida'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    textStyle: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  void _startGame() {
    final config = GameConfig(
      mode: _mode,
      playerOneName: _playerOneController.text,
      playerTwoName: _mode == GameMode.versusPlayer
          ? _playerTwoController.text
          : null,
      rows: 4,
      columns: _columns,
      aiDifficulty: _aiDifficulty,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => GameScreen(config: config)),
    );
  }
}
