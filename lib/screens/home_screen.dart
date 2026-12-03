import 'package:flutter/material.dart';

import '../data/protestant_canon.dart';
import '../logic/game_engine.dart';
import '../logic/storage_service.dart';
import '../widgets/answer_button.dart';
import 'neighbors_game_screen.dart';
import 'sequence_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.storage});

  final StorageService storage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Difficulty _difficulty = Difficulty.easy;
  GameScope _scope = GameScope.full;

  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {}); // atualiza o resumo de progresso
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.storage;
    final theme = Theme.of(context);
    final bestTime = s.bestTimeSeconds(_scope.key);

    return Scaffold(
      appBar: AppBar(title: const Text('Bíblia: Memorização')),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ProgressCard(storage: s),
              const SizedBox(height: 16),

              // ───── Modo 1 ─────
              _ModeCard(
                icon: Icons.compare_arrows,
                title: 'Quem está no meio?',
                description:
                    'Veja o livro anterior e o posterior e descubra qual está entre eles. '
                    'Você tem 3 vidas e ganha XP por combo.',
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Difficulty>(
                      segments: [
                        for (final d in Difficulty.values)
                          ButtonSegment(value: d, label: Text(d.label)),
                      ],
                      selected: {_difficulty},
                      onSelectionChanged: (v) =>
                          setState(() => _difficulty = v.first),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _difficulty == Difficulty.easy
                        ? 'Distratores de qualquer parte da Bíblia.'
                        : 'Distratores do mesmo grupo literário ou testamento.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Jogar'),
                      onPressed: () => _open(NeighborsGameScreen(
                        storage: s,
                        difficulty: _difficulty,
                      )),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ───── Modo 2 ─────
              _ModeCard(
                icon: Icons.format_list_numbered,
                title: 'A Grande Sequência',
                description:
                    'Toque no próximo livro da ordem correta até completar o bloco. '
                    'O cronômetro registra seu recorde.',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final sc in GameScope.presets)
                        ChoiceChip(
                          label: Text(sc.label),
                          selected: _scope.key == sc.key,
                          onSelected: (_) => setState(() => _scope = sc),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        bestTime == null
                            ? 'Sem recorde neste escopo'
                            : 'Recorde: ${formatSeconds(bestTime)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Jogar'),
                      onPressed: () => _open(
                        SequenceGameScreen(storage: s, scope: _scope),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.storage});

  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final best = storage.bestTimeSeconds(GameScope.full.key);
    final top = storage.topMissed(limit: 5);

    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Seu progresso', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Stat(label: 'XP total', value: '${storage.totalXp}'),
                _Stat(label: 'Partidas', value: '${storage.gamesPlayed}'),
                _Stat(
                    label: 'Recorde Vizinhos',
                    value: '${storage.neighborHighScore}'),
                _Stat(
                    label: 'Bíblia completa',
                    value: best == null ? '--:--' : formatSeconds(best)),
              ],
            ),
            if (top.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Livros que você mais erra:',
                  style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  for (final e in top)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${protestantCanon[e.key].name} (${e.value})'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
