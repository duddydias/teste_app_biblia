enum Testament {
  antigo('Antigo Testamento', 'AT'),
  novo('Novo Testamento', 'NT');

  const Testament(this.label, this.short);
  final String label;
  final String short;
}

enum BookCategory {
  pentateuco('Pentateuco', true),
  historicos('Históricos', true),
  poeticos('Poéticos', true),
  profetasMaiores('Profetas Maiores', true),
  profetasMenores('Profetas Menores', true),
  evangelhos('Evangelhos', true),
  atos('Atos', false), // 1 livro: não vira filtro de sequência
  cartasPaulinas('Cartas Paulinas', true),
  cartasGerais('Cartas Gerais', true),
  apocalipse('Apocalipse', false); // 1 livro: não vira filtro de sequência

  const BookCategory(this.label, this.selectableInSequence);
  final String label;
  final bool selectableInSequence;
}

class BibleBook {
  const BibleBook(
    this.index,
    this.name,
    this.abbreviation,
    this.testament,
    this.category,
    this.summary,
  );

  /// 0..65
  final int index;
  final String name;
  final String abbreviation;
  final Testament testament;
  final BookCategory category;
  final String summary;

  /// Posição canônica (1..66).
  int get position => index + 1;

  @override
  bool operator ==(Object other) => other is BibleBook && other.index == index;

  @override
  int get hashCode => index.hashCode;

  @override
  String toString() => 'BibleBook($index, $name)';
}
