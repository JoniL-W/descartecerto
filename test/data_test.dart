import 'package:flutter_test/flutter_test.dart';
import 'package:descartecerto/data.dart';

void main() {
  test('pesquisa ignora acentos e letras maiusculas', () {
    final result = filterPoints(
      points: collectionPoints,
      category: 'Todos',
      query: 'OLEO',
    );
    expect(result.length, 1);
    expect(result.first.id, 'parque_farol');
  });

  test('filtra tipo de residuo sem resultado validado', () {
    final result = filterPoints(
      points: collectionPoints,
      category: 'Móveis',
      query: '',
    );
    expect(result, isEmpty);
  });

  test('busca pelo nome do ecoponto', () {
    final result = filterPoints(
      points: collectionPoints,
      category: 'Pilhas',
      query: 'Farol',
    );
    expect(result.length, 1);
  });
}
