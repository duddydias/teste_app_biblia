import 'dart:math';

import '../data/protestant_canon.dart';
import '../models/bible_book.dart';

enum Difficulty {
  easy('Fácil'),
  hard('Difícil');

  const Difficulty(this.label);
  final String label;
}

enum GameMode { neighbors, sequence }

/// Escopo do modo "A Grande Sequência".
class GameScope {
  GameScope(this.key, this.label, this.books);

  final String key;
  final String label;
  final List<BibleBook> books;

  static final GameScope full =
      GameScope('full_bible', 'Bíblia completa (66)', protestantCanon);

  static final GameScope oldTestament = GameScope(
    'old_testament',
    'Antigo Testamento (39)',
    protestantCanon.where((b) => b.testament == Testament.antigo).toList(),
  );

  static final GameScope newTestament = GameScope(
    'new_testament',
    'Novo Testamento (27)',
    protestantCanon.where((b) => b.testament == Testament.novo).toList(),
  );

  factory GameScope.category(BookCategory c) => GameScope(
        c.name,
        '${c.label} (${protestantCanon.where((b) => b.category == c).length})',
        protestantCanon.where((b) => b.category == c).toList(),
      );

  static final List<GameScope> presets = [
    full,
    oldTestament,
    newTestament,
    ...BookCategory.values
        .where((c) => c.selectableInSequence)
        .map(GameScope.category),
  ];
}

class NeighborsRound {
  const NeighborsRound({
    required this.target,
    required this.previous,
    required this.next,
    required this.options,
  });

  final BibleBook target;
  final BibleBook? previous;
  final BibleBook? next;
  final List<BibleBook> options;

  String get previousLabel => previous?.name ?? '[Início da Bíblia]';
  String get nextLabel => next?.name ?? '[Fim da Bíblia]';
}

class GameResult {
  const GameResult({
    required this.mode,
    required this.headline,
    required this.correct,
    required this.errors,
    required this.xp,
    required this.missedBooks,
    this.elapsed,
    this.maxCombo = 0,
    this.newRecord = false,
  });

  final GameMode mode;
  final String headline;
  final int correct;
  final int errors;
  final int xp;
  final List<BibleBook> missedBooks;
  final Duration? elapsed;
  final int maxCombo;
  final bool newRecord;
}

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
}

String formatSeconds(int seconds) => formatDuration(Duration(seconds: seconds));

class GameEngine {
  GameEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const int maxLives = 3;
  static const int optionsCount = 4;

  // ───────────── Modo 1: Vizinhos ─────────────

  /// Baralho sem repetição (todos os 66 livros). Os livros mais errados
  /// ganham mais chance de aparecer cedo (shuffle ponderado).
  List<BibleBook> buildNeighborsDeck({Map<int, int> missedCounts = const {}}) {
    final scored = protestantCanon.map((b) {
      final weight = 1.0 + (missedCounts[b.index] ?? 0) * 2.0;
      final key = pow(_random.nextDouble(), 1 / weight).toDouble();
      return MapEntry(b, key);
    }).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  NeighborsRound buildNeighborsRound(BibleBook target, Difficulty difficulty) {
    final previous = bookBefore(target.index);
    final next = bookAfter(target.index);

    // Vizinhos já aparecem na tela, então não servem como distratores.
    final exclude = <int>{
      target.index,
      if (previous != null) previous.index,
      if (next != null) next.index,
    };

    final List<List<BibleBook>> tiers = difficulty == Difficulty.hard
        ? [
            protestantCanon.where((b) => b.category == target.category).toList(),
            protestantCanon.where((b) => b.testament == target.testament).toList(),
            protestantCanon,
          ]
        : [protestantCanon];

    final distractors = _pick(tiers, exclude, optionsCount - 1);
    final options = [target, ...distractors]..shuffle(_random);

    return NeighborsRound(
      target: target,
      previous: previous,
      next: next,
      options: options,
    );
  }

  /// Sorteia distratores percorrendo os "tiers" em ordem de prioridade.
  List<BibleBook> _pick(List<List<BibleBook>> tiers, Set<int> exclude, int count) {
    final picked = <BibleBook>[];
    final used = {...exclude};
    for (final tier in tiers) {
      final candidates = tier.where((b) => !used.contains(b.index)).toList()
        ..shuffle(_random);
      for (final b in candidates) {
        if (picked.length >= count) break;
        picked.add(b);
        used.add(b.index);
      }
      if (picked.length >= count) break;
    }
    return picked;
  }

  bool isCorrect(BibleBook answer, BibleBook expected) =>
      answer.index == expected.index;

  /// XP por acerto: 10 base + 2 por nível de combo (limitado a 10).
  int xpForCorrect(int combo) => 10 + (min(combo, 10) - 1) * 2;

  // ───────────── Modo 2: Sequência ─────────────

  List<BibleBook> sequenceOrder(GameScope scope) =>
      [...scope.books]..sort((a, b) => a.index.compareTo(b.index));

  /// 1 correto (ordered[position]) + até 3 distratores ainda não encaixados.
  List<BibleBook> buildSequenceOptions(List<BibleBook> ordered, int position) {
    final correct = ordered[position];
    final remaining = ordered.sublist(position + 1)..shuffle(_random);
    final distractors = remaining.take(optionsCount - 1).toList();

    // Fim da sequência: completa com livros já encaixados.
    if (distractors.length < optionsCount - 1) {
      final placed = ordered.sublist(0, position)..shuffle(_random);
      distractors.addAll(placed.take(optionsCount - 1 - distractors.length));
    }
    return [correct, ...distractors]..shuffle(_random);
  }

  int sequenceXp(int correct, int errors) => max(0, correct * 5 - errors * 2);
}
