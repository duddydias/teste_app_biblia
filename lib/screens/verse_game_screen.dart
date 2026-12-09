import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../logic/storage_service.dart';
import '../models/famous_verse.dart';
import '../widgets/answer_button.dart';
import '../widgets/game_status_bar.dart';
import 'results_screen.dart';

class VerseGameScreen extends StatefulWidget {
  const VerseGameScreen({
    super.key,
    required this.storage,
    required this.difficulty,
  });

  final StorageService storage;
  final Difficulty difficulty;

  @override
  State<VerseGameScreen> createState() => _VerseGameScreenState();
}

class _VerseGameScreenState extends State<VerseGameScreen> {
  final GameEngine _engine = GameEngine();
  late final List<FamousVerse> _deck;
  late VerseRound _round;

  int _roundIndex = 0;
  int _lives = GameEngine.maxLives;
  int _combo = 0;
  int _maxCombo = 0;
  int _xp = 0;
  int _correct = 0;
  int _errors = 0;
  bool _finishing = false;
  FamousVerse? _selected;
  final List<FamousVerse> _missed = [];

  String get _variantKey => 'verse_${widget.difficulty.name}';

  bool get _answered => _selected != null;
  bool get _wasCorrect =>
      _selected != null && _engine.isCorrectVerse(_selected!, _round.verse);

  @override
  void initState() {
    super.initState();
    _deck = _engine.buildVerseDeck();
    _round = _engine.buildVerseRound(_deck.first, widget.difficulty);
  }

  void _onAnswer(FamousVerse option) {
    if (_answered) return;
    final target = _round.verse;
    final correct = _engine.isCorrectVerse(option, target);

    setState(() {
      _selected = option;
      if (correct) {
        _combo++;
        _maxCombo = max(_maxCombo, _combo);
        _correct++;
        _xp += _engine.xpForCorrect(_combo);
      } else {
        _combo = 0;
        _errors++;
        _lives--;
        if (!_missed.any((v) => v.reference == target.reference)) {
          _missed.add(target);
        }
      }
    });
  }

  void _next() {
    final gameOver = _lives <= 0;
    final deckDone = _roundIndex + 1 >= _deck.length;
    if (gameOver || deckDone) {
      _finish(gameOver ? 'Fim de jogo' : 'Você passou por todos os versículos!');
      return;
    }
    setState(() {
      _roundIndex++;
      _selected = null;
      _round = _engine.buildVerseRound(_deck[_roundIndex], widget.difficulty);
    });
  }

  Future<void> _finish(String headline) async {
    if (_finishing) return;
    _finishing = true;

    final isRecord = await widget.storage.submitRun(
      _variantKey,
      score: _xp,
      correct: _correct,
    );
    await widget.storage.addXp(_xp);
    await widget.storage.incrementGames();
    if (!mounted) return;

    final result = GameResult(
      mode: GameMode.verse,
      headline: headline,
      correct: _correct,
      errors: _errors,
      xp: _xp,
      maxCombo: _maxCombo,
      missedBooks: const [],
      missedVerses: List.of(_missed),
      newRecord: isRecord && _xp > 0,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          result: result,
          playAgainBuilder: (_) => VerseGameScreen(
            storage: widget.storage,
            difficulty: widget.difficulty,
          ),
        ),
      ),
    );
  }

  AnswerState _stateFor(FamousVerse option) {
    if (!_answered) return AnswerState.idle;
    if (_engine.isCorrectVerse(option, _round.verse)) return AnswerState.correct;
    if (_engine.isCorrectVerse(option, _selected!)) return AnswerState.wrong;
    return AnswerState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Que versículo é esse? · ${widget.difficulty.label}'),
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
              GameStatusBar(
                lives: _lives,
                combo: _combo,
                xp: _xp,
                current: _roundIndex + (_answered ? 1 : 0),
                total: _deck.length,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: _VerseCard(
                    verse: _round.verse,
                    answered: _answered,
                    correct: _wasCorrect,
                    chosen: _selected,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final o in _round.options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AnswerButton(
                          label: o.reference,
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
                          label: Text(
                              _lives <= 0 ? 'Ver resultados' : 'Continuar'),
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

class _VerseCard extends StatelessWidget {
  const _VerseCard({
    required this.verse,
    required this.answered,
    required this.correct,
    required this.chosen,
  });

  final FamousVerse verse;
  final bool answered;
  final bool correct;
  final FamousVerse? chosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color bg = theme.colorScheme.surfaceContainerHighest;
    Color border = theme.colorScheme.outlineVariant;
    Color? fg;
    if (answered) {
      bg = correct ? Colors.green.shade100 : Colors.red.shade100;
      border = correct ? Colors.green.shade700 : Colors.red.shade700;
      fg = correct ? Colors.green.shade900 : Colors.red.shade900;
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
            Icon(Icons.format_quote_rounded,
                size: 32, color: fg ?? theme.colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              verse.text,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontStyle: FontStyle.italic,
                height: 1.35,
                color: fg,
              ),
            ),
            if (answered) ...[
              const SizedBox(height: 16),
              Text(
                verse.reference,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: fg,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${verse.testament.short} · ${verse.book.category.label}',
                style: theme.textTheme.labelLarge?.copyWith(color: fg),
              ),
              if (!correct && chosen != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Você escolheu: ${chosen!.reference}',
                  style: theme.textTheme.bodySmall?.copyWith(color: fg),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
