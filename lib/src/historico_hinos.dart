import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Guarda os últimos hinos abertos no APP (mais recente primeiro).
class HistoricoHinos {
  HistoricoHinos._();

  static const String _chave = 'historicoHinos';
  static const int limite = 12;

  // Serializa as gravações para evitar perda de itens quando o usuário
  // avança/retrocede hinos rapidamente.
  static Future<void> _fila = Future<void>.value();

  static Future<List<Map<String, dynamic>>> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final salvos = prefs.getStringList(_chave) ?? <String>[];
    final itens = <Map<String, dynamic>>[];
    for (final item in salvos) {
      try {
        final mapa = jsonDecode(item);
        if (mapa is Map<String, dynamic> && mapa['Id'] is String) {
          itens.add(mapa);
        }
      } catch (_) {
        // Ignora registros corrompidos.
      }
    }
    return itens;
  }

  static Future<void> registrar(String id, String titulo, String texto) {
    _fila = _fila
        .then((_) => _registrar(id, titulo, texto))
        .catchError((Object _) {});
    return _fila;
  }

  static Future<void> _registrar(String id, String titulo, String texto) async {
    final prefs = await SharedPreferences.getInstance();
    final itens = await carregar();
    itens.removeWhere((h) => h['Id'] == id);
    itens.insert(0, <String, dynamic>{
      'Id': id,
      'Titulo': titulo,
      'Texto': texto,
    });
    await prefs.setStringList(
      _chave,
      itens.take(limite).map((h) => jsonEncode(h)).toList(),
    );
  }

  static Future<void> limpar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chave);
  }
}
