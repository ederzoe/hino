import 'hino_data_source.dart';
import 'hino_data_source_factory.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  final HinoDataSource _dataSource = createHinoDataSource();

  Future<List<Map<String, dynamic>>> searchById(String id) =>
      _dataSource.searchById(id);

  Future<List<Map<String, dynamic>>> searchByText(String valor) =>
      _dataSource.searchByText(valor);

  Future<List<Map<String, dynamic>>> searchByCategoria(String valor) =>
      _dataSource.searchByCategoria(valor);

  Future<List<Map<String, dynamic>>> getVersos(String id) =>
      _dataSource.getVersos(id);

  Future<String?> getIdAdjacente(String id, bool proximo) =>
      _dataSource.getIdAdjacente(id, proximo);
}
