import '../data/protestant_canon.dart';
import 'bible_book.dart';

class FamousVerse {
  const FamousVerse({
    required this.bookIndex,
    required this.chapter,
    required this.verse,
    required this.text,
    this.verseEnd,
  });

  /// Cria a partir do nome do livro, exatamente como está em protestant_canon.dart
  /// (ex.: 'Gênesis', 'Salmos', '1 Coríntios').
  factory FamousVerse.named(
    String bookName,
    int chapter,
    int verse,
    String text, {
    int? verseEnd,
  }) {
    final i = protestantCanon.indexWhere((b) => b.name == bookName);
    if (i < 0) {
      throw ArgumentError('Livro não encontrado no cânon: "$bookName"');
    }
    return FamousVerse(
      bookIndex: i,
      chapter: chapter,
      verse: verse,
      verseEnd: verseEnd,
      text: text,
    );
  }

  final int bookIndex;
  final int chapter;
  final int verse;
  final int? verseEnd;
  final String text;

  BibleBook get book => protestantCanon[bookIndex];
  Testament get testament => book.testament;

  /// Ex.: "João 3:16" ou "Filipenses 4:6-7".
  String get reference {
    final end = verseEnd != null ? '-$verseEnd' : '';
    return '${book.name} $chapter:$verse$end';
  }
}
