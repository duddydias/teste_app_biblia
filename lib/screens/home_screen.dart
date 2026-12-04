import 'package:flutter/material.dart';

import '../data/protestant_canon.dart';
import '../logic/app_settings.dart';
import '../logic/game_engine.dart';
import '../logic/storage_service.dart';
import '../widgets/answer_button.dart';
import 'neighbors_game_screen.dart';
import 'sequence_game_screen.dart';

enum _MenuAction { language, settings }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.storage,
    required this.settings,
  });

  final StorageService storage;
  final AppSettings settings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _open(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  void _showLanguageDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Idioma'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_rounded),
              title: const Text('Português (Brasil)'),
              subtitle: const Text('Idioma padrão'),
              onTap: () {
                widget.settings.setLanguage('pt_BR');
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _openSettingsPlaceholder() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const _SettingsPlaceholderScreen()),
    );
  }

  void _showNeighborsSheet() {
    final theme = Theme.of(context);
    final s = widget.storage;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quem está no meio?',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Escolha a variação do desafio para jogar:',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final diff in Difficulty.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _SubModeTile(
                      title: 'Modo ${diff.label}',
                      subtitle: diff == Difficulty.easy
                          ? 'Distratores de qualquer parte da Bíblia.'
                          : 'Distratores do mesmo grupo literário ou testamento.',
                      icon: diff == Difficulty.easy
                          ? Icons.bolt_rounded
                          : Icons.local_fire_department_rounded,
                      unlocked: true,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _open(NeighborsGameScreen(
                          storage: s,
                          difficulty: diff,
                        ));
                      },
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: _SubModeTile(
                    title: 'Menos alternativas',
                    subtitle: 'Em breve — desafio rápido com menos opções.',
                    icon: Icons.filter_2_rounded,
                    unlocked: false,
                  ),
                ),
                const _SubModeTile(
                  title: 'Modo Escrevendo',
                  subtitle: 'Em breve — digite o nome do livro sem dicas.',
                  icon: Icons.keyboard_alt_outlined,
                  unlocked: false,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSequenceSheet() {
    final theme = Theme.of(context);
    final s = widget.storage;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A Grande Sequência',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Complete todos os blocos na ordem correta:',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: GameScope.presets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final scope = GameScope.presets[index];
                      final best = s.bestTimeSeconds(scope.key);
                      final completed = best != null;
                      return _SubModeTile(
                        title: scope.label,
                        subtitle: completed
                            ? 'Concluído • Recorde: ${formatSeconds(best)}'
                            : 'Ainda não concluído',
                        icon: completed
                            ? Icons.check_circle_rounded
                            : Icons.timer_outlined,
                        unlocked: true,
                        completed: completed,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _open(SequenceGameScreen(storage: s, scope: scope));
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showComingSoon(String modeName) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$modeName estará disponível em breve.'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.storage;
    final settings = widget.settings;
    final theme = Theme.of(context);

    // Contagem de sub-desafios concluídos
    final sequenceCompleted = GameScope.presets
        .where((sc) => s.bestTimeSeconds(sc.key) != null)
        .length;
    final sequenceTotal = GameScope.presets.length;

    // Para "Quem está no meio?", considera 1 concluído se já houver pontuação,
    // de 4 variações planejadas (Fácil, Difícil, Menos alternativas, Escrevendo).
    final neighborsCompleted = s.neighborHighScore > 0 ? 1 : 0;
    const neighborsTotal = 4;

    final modes = <_GameModeItem>[
      _GameModeItem(
        title: 'Quem está no meio?',
        completed: neighborsCompleted,
        total: neighborsTotal,
        illustration: _ModeIllustrationType.neighbors,
        accentColor: theme.colorScheme.primary,
        onTap: _showNeighborsSheet,
      ),
      _GameModeItem(
        title: 'A Grande Sequência',
        completed: sequenceCompleted,
        total: sequenceTotal,
        illustration: _ModeIllustrationType.sequence,
        accentColor: const Color(0xFF38BDF8),
        onTap: _showSequenceSheet,
      ),
      _GameModeItem(
        title: 'Versículo Oculto',
        completed: 0,
        total: 3,
        illustration: _ModeIllustrationType.locked,
        accentColor: theme.colorScheme.outline,
        locked: true,
        onTap: () => _showComingSoon('Versículo Oculto'),
      ),
      _GameModeItem(
        title: 'Linha do Tempo',
        completed: 0,
        total: 3,
        illustration: _ModeIllustrationType.locked,
        accentColor: theme.colorScheme.outline,
        locked: true,
        onTap: () => _showComingSoon('Linha do Tempo'),
      ),
      _GameModeItem(
        title: 'Ordem Inversa',
        completed: 0,
        total: 2,
        illustration: _ModeIllustrationType.locked,
        accentColor: theme.colorScheme.outline,
        locked: true,
        onTap: () => _showComingSoon('Ordem Inversa'),
      ),
      _GameModeItem(
        title: 'Desafio Relâmpago',
        completed: 0,
        total: 3,
        illustration: _ModeIllustrationType.locked,
        accentColor: theme.colorScheme.outline,
        locked: true,
        onTap: () => _showComingSoon('Desafio Relâmpago'),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              // ───── 1. TOPO FIXO: Barra do App ─────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Geek Bible',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: settings.soundEnabled
                          ? 'Desativar som'
                          : 'Ativar som',
                      onPressed: () {
                        settings.toggleSound();
                        setState(() {});
                      },
                      icon: Icon(
                        settings.soundEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        color: settings.soundEnabled
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    IconButton(
                      tooltip: settings.isDarkMode
                          ? 'Mudar para modo claro'
                          : 'Mudar para modo escuro',
                      onPressed: () {
                        settings.toggleTheme();
                        setState(() {});
                      },
                      icon: Icon(
                        settings.isDarkMode
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                    PopupMenuButton<_MenuAction>(
                      tooltip: 'Mais opções',
                      position: PopupMenuPosition.under,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      onSelected: (action) {
                        switch (action) {
                          case _MenuAction.language:
                            _showLanguageDialog();
                          case _MenuAction.settings:
                            _openSettingsPlaceholder();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: _MenuAction.language,
                          child: Row(
                            children: [
                              Icon(Icons.translate_rounded, size: 20),
                              SizedBox(width: 10),
                              Text('Idioma'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: _MenuAction.settings,
                          child: Row(
                            children: [
                              Icon(Icons.settings_outlined, size: 20),
                              SizedBox(width: 10),
                              Text('Configurações'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ───── 2. TOPO FIXO: Card de Progresso e Erros ─────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: _ProgressCard(storage: s),
              ),

              Divider(
                height: 1,
                thickness: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),

              // ───── 3. MEIO ROLÁVEL: Grid de Modos de Jogo ─────
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  itemCount: modes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.96,
                  ),
                  itemBuilder: (context, index) => _GameModeTile(
                    item: modes[index],
                  ),
                ),
              ),

              // ───── 4. RODAPÉ FIXO: Espaço para Futuros Anúncios ─────
              const _AdBannerPlaceholder(),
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
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Stat(label: 'XP total', value: '${storage.totalXp}'),
                _Stat(label: 'Partidas', value: '${storage.gamesPlayed}'),
                _Stat(
                  label: 'Rec. Vizinhos',
                  value: '${storage.neighborHighScore}',
                ),
                _Stat(
                  label: 'Bíblia toda',
                  value: best == null ? '--:--' : formatSeconds(best),
                ),
              ],
            ),
            if (top.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Livros que você mais erra:',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 28,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: top.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final e = top[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${protestantCanon[e.key].name} (${e.value})',
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                    );
                  },
                ),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

enum _ModeIllustrationType { neighbors, sequence, locked }

class _GameModeItem {
  const _GameModeItem({
    required this.title,
    required this.completed,
    required this.total,
    required this.illustration,
    required this.accentColor,
    required this.onTap,
    this.locked = false,
  });

  final String title;
  final int completed;
  final int total;
  final _ModeIllustrationType illustration;
  final Color accentColor;
  final VoidCallback onTap;
  final bool locked;
}

class _GameModeTile extends StatelessWidget {
  const _GameModeTile({required this.item});

  final _GameModeItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLocked = item.locked;

    return Opacity(
      opacity: isLocked ? 0.55 : 1.0,
      child: Material(
        color: theme.cardTheme.color ?? theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isLocked
                    ? theme.colorScheme.outlineVariant
                    : item.accentColor.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Nome do modo em cima
                Text(
                  item.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),

                // Ilustração central
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: 88,
                      height: 60,
                      child: CustomPaint(
                        painter: _ModeIllustrationPainter(
                          type: item.illustration,
                          accent: item.accentColor,
                          muted: theme.colorScheme.outlineVariant,
                          surface: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ),
                ),

                // Contador x/y embaixo
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isLocked
                        ? theme.colorScheme.surfaceContainerHighest
                        : item.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isLocked ? 'Em breve' : '${item.completed}/${item.total}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isLocked
                          ? theme.colorScheme.onSurfaceVariant
                          : item.accentColor,
                    ),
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

class _ModeIllustrationPainter extends CustomPainter {
  const _ModeIllustrationPainter({
    required this.type,
    required this.accent,
    required this.muted,
    required this.surface,
  });

  final _ModeIllustrationType type;
  final Color accent;
  final Color muted;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case _ModeIllustrationType.neighbors:
        _paintNeighbors(canvas, size);
      case _ModeIllustrationType.sequence:
        _paintSequence(canvas, size);
      case _ModeIllustrationType.locked:
        _paintLocked(canvas, size);
    }
  }

  void _paintNeighbors(Canvas canvas, Size size) {
    final sideFill = Paint()..color = surface;
    final sideBorder = Paint()
      ..color = muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final leftRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 14, 22, 32),
      const Radius.circular(6),
    );
    final rightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width - 24, 14, 22, 32),
      const Radius.circular(6),
    );

    canvas.drawRRect(leftRect, sideFill);
    canvas.drawRRect(leftRect, sideBorder);
    canvas.drawRRect(rightRect, sideFill);
    canvas.drawRRect(rightRect, sideBorder);

    // Card central destacado
    final centerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width / 2 - 15, 6, 30, 48),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      centerRect,
      Paint()..color = accent.withValues(alpha: 0.2),
    );
    canvas.drawRRect(
      centerRect,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Símbolo "?" no centro
    final tp = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: accent,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        (size.height - tp.height) / 2,
      ),
    );
  }

  void _paintSequence(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = accent.withValues(alpha: 0.55)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final p1 = Offset(14, size.height - 14);
    final p2 = Offset(size.width / 2, size.height / 2);
    final p3 = Offset(size.width - 14, 14);

    canvas.drawLine(p1, p2, linePaint);
    canvas.drawLine(p2, p3, linePaint);

    final nodeFill = Paint()..color = surface;
    final nodeBorder = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    for (final p in [p1, p2]) {
      canvas.drawCircle(p, 7, nodeFill);
      canvas.drawCircle(p, 7, nodeBorder);
    }

    // Último nó preenchido
    canvas.drawCircle(p3, 8.5, Paint()..color = accent);
  }

  void _paintLocked(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2 + 6),
        width: 26,
        height: 22,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(body, Paint()..color = surface);
    canvas.drawRRect(body, stroke);

    final shackle = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 5),
      width: 14,
      height: 16,
    );
    canvas.drawArc(shackle, 3.14159, 3.14159, false, stroke);
  }

  @override
  bool shouldRepaint(covariant _ModeIllustrationPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.accent != accent ||
        oldDelegate.muted != muted ||
        oldDelegate.surface != surface;
  }
}

class _SubModeTile extends StatelessWidget {
  const _SubModeTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.unlocked,
    this.completed = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool unlocked;
  final bool completed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: unlocked ? 1.0 : 0.5,
      child: Material(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: unlocked ? onTap : null,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: completed
                      ? const Color(0xFF22C55E)
                      : unlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (unlocked)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                else
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdBannerPlaceholder extends StatelessWidget {
  const _AdBannerPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      height: 56,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Center(
        child: Text(
          'ESPAÇO RESERVADO PARA ANÚNCIOS',
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 1.1,
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _SettingsPlaceholderScreen extends StatelessWidget {
  const _SettingsPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: Center(
        child: Text(
          'Nenhuma configuração adicional por enquanto.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}