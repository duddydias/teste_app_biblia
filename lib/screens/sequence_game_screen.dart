import 'dart:async';

import 'package:flutter/material.dart';

import '../logic/game_engine.dart';
import '../logic/storage_service.dart';
import '../models/bible_book.dart';
import '../widgets/answer_button.dart';
import 'results_screen.dart';

class SequenceGameScreen extends StatefulWidget {
  const SequenceGameScreen({
    super.key,
    required this.storage,
    required this.scope,
  });

  final StorageService storage;
  final GameScope scope;

  @override
  State<SequenceGameScreen> createState() => _SequenceGameScreenState();
}

class _SequenceGameScreenState extends State<SequenceGameScreen> {
  final GameEngine _engine = GameEngine();
  final Stopwatch _stopwatch = Stopwatch();
  final ScrollController _scroll = ScrollController();

  late final List<BibleBook> _ordered;
  late List<BibleBook> _options;

  int _position = 0;
  int _errors = 0;
  int? _wrongIndex;
  bool _finishing = false;
  final List<BibleBook> _missed = [];

  @override
  void initState() {
    super.initState();
    _ordered = _engine.sequenceOrder(widget.scope);
    _options = _engine.buildSequenceOptions(_ordered, 0);
    _stopwatch.start();
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _scroll.dispose();
    super.dispose();
  }

  void _onTap(BibleBook book) {
    if (_finishing) return;
    final expected = _ordered[_position];

    if (_engine.isCorrect(book, expected)) {
      final nextPos = _position + 1;
      if (nextPos >= _ordered.length) {
        setState(() {
          _position = nextPos;
          _wrongIndex = null;
        });
        _finish();
        return;
      }
      setState(() {
        _position = nextPos;
        _wrongIndex = null;
        _options = _engine.buildSequenceOptions(_ordered, nextPos);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } else {
      setState(() {
        _errors++;
        _wrongIndex = book.index;
        if (!_missed.any((b) => b.index == expected.index)) _missed.add(expected);
      });
      widget.storage.incrementMissed(expected.index);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _wrongIndex == book.index) {
          setState(() => _wrongIndex = null);
        }
      });
    }
  }

  Future<void> _finish() async {
    _finishing = true;
    _stopwatch.stop();
    final elapsed = _stopwatch.elapsed;
    final seconds = elapsed.inSeconds < 1 ? 1 : elapsed.inSeconds;
    final xp = _engine.sequenceXp(_ordered.length, _errors);

    final newRecord =
        await widget.storage.submitBestTime(widget.scope.key, seconds);
    await widget.storage.addXp(xp);
    await widget.storage.incrementGames();
    if (!mounted) return;

    final result = GameResult(
      mode: GameMode.sequence,
      headline: 'Sequência completa!',
      correct: _ordered.length,
      errors: _errors,
      xp: xp,
      elapsed: elapsed,
      missedBooks: List.of(_missed),
      newRecord: newRecord,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          result: result,
          playAgainBuilder: (_) => SequenceGameScreen(
            storage: widget.storage,
            scope: widget.scope,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final itemCount =
        _position < _ordered.length ? _position + 1 : _position;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scope.label),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _ElapsedText(stopwatch: _stopwatch)),
          ),
        ],
      ),
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$_position / ${_ordered.length}',
                            style: theme.textTheme.titleMedium),
                        Row(
                          children: [
                            Icon(Icons.error_outline,
                                size: 18, color: Colors.red.shade700),
                            const SizedBox(width: 4),
                            Text('$_errors erro(s)'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _position / _ordered.length,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              // Parte superior: livros já encaixados
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: itemCount,
                  itemBuilder: (context, i) {
                    if (i < _position) {
                      return _PlacedTile(
                        key: ValueKey(_ordered[i].index),
                        book: _ordered[i],
                      );
                    }
                    return _NextSlot(number: _ordered[i].position);
                  },
                ),
              ),
              // Parte inferior: opções
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Qual é o próximo livro?',
                        style: theme.textTheme.labelLarge),
                    const SizedBox(height: 8),
                    if (_position < _ordered.length)
                      for (final o in _options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AnswerButton(
                            label: o.name,
                            state: o.index == _wrongIndex
                                ? AnswerState.wrong
                                : AnswerState.idle,
                            onTap: () => _onTap(o),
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

class _ElapsedText extends StatefulWidget {
  const _ElapsedText({required this.stopwatch});

  final Stopwatch stopwatch;

  @override
  State<_ElapsedText> createState() => _ElapsedTextState();
}

class _ElapsedTextState extends State<_ElapsedText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 20),
          const SizedBox(width: 4),
          Text(
            formatDuration(widget.stopwatch.elapsed),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );
}

class _PlacedTile extends StatelessWidget {
  const _PlacedTile({super.key, required this.book});

  final BibleBook book;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 12), child: child),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade300),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
            const SizedBox(width: 10),
            Text(
              '${book.position}. ${book.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextSlot extends StatelessWidget {
  const _NextSlot({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: Text(
        '$number. ?',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: scheme.primary,
        ),
      ),
    );
  }
}
