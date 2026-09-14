import 'package:flutter_test/flutter_test.dart';
import 'package:hinos/src/hino_data_source_web.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final dataSource = HinoJsonDataSource();

  test('carrega a estrofe adicionada ao H287', () async {
    final verses = await dataSource.getVersos('H287');

    expect(verses, hasLength(38));
    expect(
      verses.where((verse) => verse['Estrofe'] == 3).map(
            (verse) => verse['Texto'],
          ),
      contains('Com Jesus na cruz fui morto?'),
    );
  });

  test('pesquisa o conteúdo normalizado dos hinos', () async {
    final results = await dataSource.searchByText('vãos esforços');

    expect(results.map((hymn) => hymn['Id']), contains('H287'));
  });

  test('pesquisa um hino pelo número', () async {
    final results = await dataSource.searchById('287');

    expect(results.single['Id'], 'H287');
  });
}
