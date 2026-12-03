import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../logic/storage_service.dart';
import '../models/bible_book.dart';
import '../widgets/answer_button.dart';
import 'results_screen.dart';

class NeighborsGameScreen extends StatefulWidget {
  const NeighborsGameScreen({
    super.key,
    required this.storage,
    required this.difficulty,
  });

  final StorageService storage;
  final Difficulty difficulty;

  @override
  State<NeighborsGameScreen> createState() => _NeighborsGameScreenState();
}

class _NeighborsGameScreenState extends State<NeighborsGameScreen> {
  final GameEngine _engine = GameEngine();
  late final List<BibleBook> _deck;
  late NeighborsRound _round;

  int _roundIndex = 0;
  int _lives = GameEngine.maxLives;
  int _combo = 0;
  int _maxCombo = 0;
  int _xp = 0;
  int _correct = 0;
  int _errors = 0;
  bool _finishing = false;
  BibleBook? _selected;
  final List<BibleBook> _missed = [];

  bool get _answered => _selected != null;
  bool get _wasCorrect =>
      _selected != null && _engine.isCorrect(_selected!, _round.target);

  @override
  void initState() {
    super.initState();
    _deck = _engine.buildNeighborsDeck(
      missedCounts: widget.storage.missedBooksCount,
    );
    _round = _engine.buildNeighborsRound(_deck.first, widget.difficulty);
  }

  void _onAnswer(BibleBook book) {
    if (_answered) return;
    final target = _round.target;
    final correct = _engine.isCorrect(book, target);

    setState(() {
      _selected = book;
      if (correct) {
        _combo++;
        _maxCombo = max(_maxCombo, _combo);
        _correct++;
        _xp += _engine.xpForCorrect(_combo);
      } else {
        _combo = 0;
        _errors++;
        _lives--;
        if (!_missed.any((b) => b.index == target.index)) _missed.add(target);
      }
    });

    if (correct) {
      widget.storage.decrementMissed(target.index);
    } else {
      widget.storage.incrementMissed(target.index);
    }
  }

  void _next() {
    final gameOver = _lives <= 0;
    final deckDone = _roundIndex + 1 >= _deck.length;
    if (gameOver || deckDone) {
      _finish(gameOver ? 'Fim de jogo' : 'Você percorreu a Bíblia toda!');
      return;
    }
    setState(() {
      _roundIndex++;
      _selected = null;
      _round = _engine.buildNeighborsRound(_deck[_roundIndex], widget.difficulty);
    });
  }

  Future<void> _finish(String headline) async {
    if (_finishing) return;
    _finishing = true;

    final newRecord = await widget.storage.submitNeighborScore(_xp);
    await widget.storage.addXp(_xp);
    await widget.storage.incrementGames();
    if (!mounted) return;

    final result = GameResult(
      mode: GameMode.neighbors,
      headline: headline,
      correct: _correct,
      errors: _errors,
      xp: _xp,
      maxCombo: _maxCombo,
      missedBooks: List.of(_missed),
      newRecord: newRecord && _xp > 0,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          result: result,
          playAgainBuilder: (_) => NeighborsGameScreen(
            storage: widget.storage,
            difficulty: widget.difficulty,
          ),
        ),
      ),
    );
  }

  AnswerState _stateFor(BibleBook option) {
    if (!_answered) return AnswerState.idle;
    if (option.index == _round.target.index) return AnswerState.correct;
    if (option.index == _selected!.index) return AnswerState.wrong;
    return AnswerState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quem está no meio? · ${widget.difficulty.label}'),
        actions: [
          TextButton(
            onPressed: () => _finish('Partida encerrada'),
            child: const Text('Encerrar'),
          ),
        ],
      ),
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              _StatusBar(
                lives: _lives,
                combo: _combo,
                xp: _xp,
                current: _roundIndex + (_answered ? 1 : 0),
                total: _deck.length,
              ),
              // Parte central (rolável em telas pequenas)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      _NeighborCard(
                        caption: 'Livro anterior',
                        label: _round.previousLabel,
                        isEdge: _round.previous == null,
                      ),
                      const Icon(Icons.arrow_downward, color: Colors.grey),
                      _CenterCard(
                        target: _round.target,
                        answered: _answered,
                        correct: _wasCorrect,
                        chosen: _selected,
                      ),
                      const Icon(Icons.arrow_downward, color: Colors.grey),
                      _NeighborCard(
                        caption: 'Livro posterior',
                        label: _round.nextLabel,
                        isEdge: _round.next == null,
                      ),
                    ],
                  ),
                ),
              ),
              // Respostas na metade inferior (uso com uma mão)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final o in _round.options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AnswerButton(
                          label: o.name,
                          state: _stateFor(o),
                          onTap: _answered ? null : () => _onAnswer(o),
                        ),
                      ),
                    if (_answered)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: _next,
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(_lives <= 0 ? 'Ver resultados' : 'Continuar'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.lives,
    required this.combo,
    required this.xp,
    required this.current,
    required this.total,
  });

  final int lives;
  final int combo;
  final int xp;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  for (var i = 0; i < GameEngine.maxLives; i++)
                    Icon(
                      i < lives ? Icons.favorite : Icons.favorite_border,
                      color: Colors.red,
                    ),
                ],
              ),
              _Pill(icon: Icons.local_fire_department, text: 'x$combo'),
              _Pill(icon: Icons.star, text: '$xp XP'),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: current / total, minHeight: 6),
          ),
          const SizedBox(height: 2),
          Text('$current / $total', style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _NeighborCard extends StatelessWidget {
  const _NeighborCard({
    required this.caption,
    required this.label,
    required this.isEdge,
  });

  final String caption;
  final String label;
  final bool isEdge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(caption, style: theme.textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontStyle: isEdge ? FontStyle.italic : FontStyle.normal,
              color: isEdge ? theme.colorScheme.outline : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterCard extends StatelessWidget {
  const _CenterCard({
    required this.target,
    required this.answered,
    required this.correct,
    required this.chosen,
  });

  final BibleBook target;
  final bool answered;
  final bool correct;
  final BibleBook? chosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color bg = theme.colorScheme.surfaceContainerHighest;
    Color border = theme.colorScheme.outlineVariant;
    if (answered) {
      bg = correct ? Colors.green.shade100 : Colors.red.shade100;
      border = correct ? Colors.green.shade700 : Colors.red.shade700;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 2),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              answered ? target.name : '?',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (answered) ...[
              const SizedBox(height: 4),
              Text(
                '${target.testament.short} · ${target.category.label} · nº ${target.position}',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Text(
                target.summary,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (!correct && chosen != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Você escolheu: ${chosen!.name}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.red.shade900),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
