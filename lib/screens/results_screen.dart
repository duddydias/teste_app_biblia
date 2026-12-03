import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../data/protestant_canon.dart';
import '../widgets/answer_button.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.result,
    required this.playAgainBuilder,
  });

  final GameResult result;
  final WidgetBuilder playAgainBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Icon(
                result.newRecord ? Icons.emoji_events : Icons.flag_circle,
                size: 72,
                color: result.newRecord
                    ? Colors.amber.shade700
                    : theme.colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                result.headline,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (result.newRecord)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Chip(
                      avatar: const Icon(Icons.star, size: 18),
                      label: const Text('Novo recorde pessoal!'),
                      backgroundColor: Colors.amber.shade100,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _StatTile(label: 'Acertos', value: '${result.correct}'),
                  _StatTile(label: 'Erros', value: '${result.errors}'),
                  _StatTile(label: 'XP', value: '+${result.xp}'),
                  if (result.elapsed != null)
                    _StatTile(
                        label: 'Tempo',
                        value: formatDuration(result.elapsed!)),
                  if (result.mode == GameMode.neighbors)
                    _StatTile(label: 'Melhor combo', value: 'x${result.maxCombo}'),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Livros para revisar (${result.missedBooks.length})',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (result.missedBooks.isEmpty)
                Card(
                  color: Colors.green.shade50,
                  child: const ListTile(
                    leading: Icon(Icons.verified, color: Colors.green),
                    title: Text('Nenhum erro nesta rodada. Excelente!'),
                  ),
                )
              else
                for (final b in result.missedBooks)
                  Card(
                    child: ListTile(
                      isThreeLine: true,
                      leading: CircleAvatar(child: Text('${b.position}')),
                      title: Text(b.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        'Entre ${bookBefore(b.index)?.name ?? 'Início da Bíblia'} '
                        'e ${bookAfter(b.index)?.name ?? 'Fim da Bíblia'}\n'
                        '${b.summary}',
                      ),
                    ),
                  ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text('Início'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: playAgainBuilder),
                    ),
                    child: const Text('Jogar de novo'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(value,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
