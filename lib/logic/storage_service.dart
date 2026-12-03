import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._(this._prefs, this._missed);

  static const _kNeighborHigh = 'neighbor_high_score';
  static const _kMissed = 'missed_books_count';
  static const _kXp = 'total_xp';
  static const _kGames = 'games_played';

  final SharedPreferences _prefs;
  final Map<int, int> _missed;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final missed = <int, int>{};
    final raw = prefs.getString(_kMissed);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          final i = int.tryParse(k);
          if (i != null && v is int && v > 0) missed[i] = v;
        });
      } catch (_) {
        // JSON corrompido: começa do zero.
      }
    }
    return StorageService._(prefs, missed);
  }

  // ── Livros mais errados (JSON: {"índice": contagem}) ──
  Map<int, int> get missedBooksCount => Map.unmodifiable(_missed);

  Future<void> incrementMissed(int bookIndex) async {
    _missed[bookIndex] = (_missed[bookIndex] ?? 0) + 1;
    await _saveMissed();
  }

  /// Acertar um livro "difícil" reduz o peso dele no sorteio.
  Future<void> decrementMissed(int bookIndex) async {
    final current = _missed[bookIndex];
    if (current == null) return;
    if (current <= 1) {
      _missed.remove(bookIndex);
    } else {
      _missed[bookIndex] = current - 1;
    }
    await _saveMissed();
  }

  Future<void> _saveMissed() => _prefs.setString(
        _kMissed,
        jsonEncode(_missed.map((k, v) => MapEntry(k.toString(), v))),
      );

  List<MapEntry<int, int>> topMissed({int limit = 5}) {
    final entries = _missed.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).toList();
  }

  // ── Modo Vizinhos ──
  int get neighborHighScore => _prefs.getInt(_kNeighborHigh) ?? 0;

  Future<bool> submitNeighborScore(int score) async {
    if (score > neighborHighScore) {
      await _prefs.setInt(_kNeighborHigh, score);
      return true;
    }
    return false;
  }

  // ── Modo Sequência (segundos). Bíblia completa => best_time_full_bible ──
  String _timeKey(String scopeKey) => 'best_time_$scopeKey';

  int? bestTimeSeconds(String scopeKey) => _prefs.getInt(_timeKey(scopeKey));

  Future<bool> submitBestTime(String scopeKey, int seconds) async {
    final best = bestTimeSeconds(scopeKey);
    if (best == null || seconds < best) {
      await _prefs.setInt(_timeKey(scopeKey), seconds);
      return true;
    }
    return false;
  }

  // ── Estatísticas gerais ──
  int get totalXp => _prefs.getInt(_kXp) ?? 0;
  Future<void> addXp(int xp) => _prefs.setInt(_kXp, totalXp + xp);

  int get gamesPlayed => _prefs.getInt(_kGames) ?? 0;
  Future<void> incrementGames() => _prefs.setInt(_kGames, gamesPlayed + 1);
}
