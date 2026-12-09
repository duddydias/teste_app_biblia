import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../logic/storage_service.dart';
import '../widgets/answer_button.dart';

const _recordColor = Color(0xFFF5A623);

class RecordInfo {
  const RecordInfo(this.label, this.value);
  final String label;
  final String value;
}

class ModeVariant {
  const ModeVariant({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.records = const [],
    this.locked = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<RecordInfo> records;
  final bool locked;
  final VoidCallback? onTap;

  bool get hasRecord => records.isNotEmpty;
}

/// Recordes de pontuação (Vizinhos e Versículos).
List<RecordInfo> scoreRecords(StorageService s, String key) {
  final score = s.bestScore(key);
  if (score <= 0) return const [];
  return [
    RecordInfo('Recorde', '$score pts'),
    RecordInfo('Acertos', '${s.bestCorrect(key)}'),
  ];
}

/// Recorde de tempo (Sequência).
List<RecordInfo> timeRecords(StorageService s, String scopeKey) {
  final best = s.bestTimeSeconds(scopeKey);
  if (best == null) return const [];
  return [RecordInfo('Melhor tempo', formatSeconds(best))];
}

class ModeMenuScreen extends StatelessWidget {
  const ModeMenuScreen({
    super.key,
    required this.storage,
    required this.title,
    required this.description,
    required this.variantsBuilder,
  });

  final StorageService storage;
  final String title;
  final String description;

  /// Chamado a cada atualização do storage, então os recordes ficam sempre
  /// em dia. `play` abre a tela do jogo por cima deste menu.
  final List<ModeVariant> Function(void Function(Widget screen) play)
      variantsBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ContentWidth(
          child: ListenableBuilder(
            listenable: storage,
            builder: (context, _) {
              final variants = variantsBuilder(
                (screen) => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => screen),
                ),
              );
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final v in variants)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _VariantCard(variant: v),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _VariantCard extends StatelessWidget {
  const _VariantCard({required this.variant});

  final ModeVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = variant;

    return Opacity(
      opacity: v.locked ? 0.5 : 1.0,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: v.locked ? null : v.onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      v.hasRecord ? Icons.check_circle_rounded : v.icon,
                      color: v.hasRecord
                          ? const Color(0xFF22C55E)
                          : v.locked
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            v.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      v.locked
                          ? Icons.lock_outline_rounded
                          : Icons.chevron_right_rounded,
                      size: v.locked ? 18 : 24,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                if (!v.locked) ...[
                  const SizedBox(height: 12),
                  if (v.records.isEmpty)
                    Text(
                      'Sem recorde ainda. Jogue para registrar o primeiro!',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in v.records) _RecordChip(info: r),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecordChip extends StatelessWidget {
  const _RecordChip({required this.info});

  final RecordInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _recordColor.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _recordColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded, size: 18, color: _recordColor),
          const SizedBox(width: 6),
          Text(
            '${info.label}: ',
            style: theme.textTheme.labelMedium,
          ),
          Text(
            info.value,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
