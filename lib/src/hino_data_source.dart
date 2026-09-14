abstract class HinoDataSource {
  Future<List<Map<String, dynamic>>> searchById(String id);

  Future<List<Map<String, dynamic>>> searchByText(String valor);

  Future<List<Map<String, dynamic>>> searchByCategoria(String valor);

  Future<List<Map<String, dynamic>>> getVersos(String id);
}
