dart run tool/generate_seed.dart > seed.sql

  import 'package:biblia_memoria/data/protestant_canon.dart';

String q(String s) => "'${s.replaceAll("'", "''")}'";

void main() {
  final rows = protestantCanon.map((k) =>
      '(${k.index}, ${q(k.name)}, ${q(k.abbreviation)}, '
      '${q(k.testament.name)}, ${q(k.category.name)}, ${q(k.summary)})');
  print('INSERT INTO books (book_index, name, abbreviation, testament, category, summary) VALUES');
  print('${rows.join(',\n')};');
}
