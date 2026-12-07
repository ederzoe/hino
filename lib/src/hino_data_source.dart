abstract class HinoDataSource {
  Future<List<Map<String, dynamic>>> searchById(String id);

  Future<List<Map<String, dynamic>>> searchByText(String valor);

  Future<List<Map<String, dynamic>>> searchByCategoria(String valor);

  Future<List<Map<String, dynamic>>> getVersos(String id);

  /// Retorna o Id do hino seguinte (ou anterior) segundo a coluna Ordem:
  /// H1..H500, C1..C100, S1..S150 e, por fim, os Novos.
  /// Retorna null quando não há hino nessa direção.
  Future<String?> getIdAdjacente(String id, bool proximo);
}
