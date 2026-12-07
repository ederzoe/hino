import 'dart:convert';

import 'package:diacritic/diacritic.dart';
import 'package:flutter/services.dart';

import 'hino_data_source.dart';

HinoDataSource createPlatformHinoDataSource() => HinoJsonDataSource();

class HinoJsonDataSource implements HinoDataSource {
  Future<List<Map<String, dynamic>>>? _hymnsFuture;

  Future<List<Map<String, dynamic>>> get _hymns =>
      _hymnsFuture ??= _loadHymns();

  Future<List<Map<String, dynamic>>> _loadHymns() async {
    final contents = await rootBundle.loadString('assets/db/hinos.json');
    final decoded = jsonDecode(contents) as List<dynamic>;
    return decoded.map((item) {
      final hymn = Map<String, dynamic>.from(item as Map);
      hymn['Versos'] = (hymn['Versos'] as List<dynamic>)
          .map((verse) => Map<String, dynamic>.from(verse as Map))
          .toList(growable: false);
      hymn['_PalavrasPesquisa'] = _buildSearchWords(hymn);
      return hymn;
    }).toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> searchById(String id) async {
    final hymns = await _hymns;
    final normalizedId = id.toLowerCase();
    return hymns
        .where((hymn) {
          final hymnId = hymn['Id'] as String;
          return hymnId.toLowerCase().contains(normalizedId) &&
              hymn['Categoria'] != 'N' &&
              hymnId.length == id.length + 1;
        })
        .take(4)
        .map(_searchResult)
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> searchByText(String valor) async {
    final normalizedValue = _normalize(valor);
    if (normalizedValue.isEmpty) return [];

    final terms = normalizedValue.split(' ');
    final hymns = await _hymns;
    final matches = hymns.where((hymn) {
      final hymnId = (hymn['Id'] as String).toLowerCase();
      if (hymnId == normalizedValue) return true;

      final words = hymn['_PalavrasPesquisa'] as List<String>;
      return terms.every(
        (term) => words.any((word) => word.startsWith(term)),
      );
    }).toList(growable: false)
      ..sort((left, right) {
        final leftExact =
            (left['Id'] as String).toLowerCase() == normalizedValue;
        final rightExact =
            (right['Id'] as String).toLowerCase() == normalizedValue;
        if (leftExact != rightExact) return leftExact ? -1 : 1;
        return (left['Ordem'] as int).compareTo(right['Ordem'] as int);
      });

    return matches
        .take(12)
        .map((hymn) => _searchResult(hymn, query: normalizedValue))
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> searchByCategoria(String valor) async {
    final hymns = await _hymns;
    return hymns.where((hymn) => hymn['Categoria'] == valor).map((hymn) {
      final verse = _verses(hymn).first;
      return <String, dynamic>{
        'Id': hymn['Id'],
        'IdHino': hymn['Id'],
        'Titulo': hymn['Titulo'],
        'Coro': verse['Coro'],
        'Ordem': verse['Ordem'],
        'Texto': verse['Texto'],
      };
    }).toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> getVersos(String id) async {
    final hymns = await _hymns;
    Map<String, dynamic>? hymn;
    for (final item in hymns) {
      if (item['Id'] == id) {
        hymn = item;
        break;
      }
    }
    if (hymn == null) return [];

    return _verses(hymn).map((verse) {
      return <String, dynamic>{
        'IdHino': hymn!['Id'],
        'Titulo': hymn['Titulo'],
        'Coro': verse['Coro'],
        'Ordem': verse['Ordem'],
        'Texto': verse['Texto'],
        'Estrofe': verse['Estrofe'],
      };
    }).toList(growable: false);
  }

  @override
  Future<String?> getIdAdjacente(String id, bool proximo) async {
    final hymns = List<Map<String, dynamic>>.from(await _hymns)
      ..sort((a, b) => (a['Ordem'] as int).compareTo(b['Ordem'] as int));
    final index = hymns.indexWhere((hymn) => hymn['Id'] == id);
    if (index < 0) return null;
    final destino = proximo ? index + 1 : index - 1;
    if (destino < 0 || destino >= hymns.length) return null;
    return hymns[destino]['Id'] as String;
  }

  Map<String, dynamic> _searchResult(
    Map<String, dynamic> hymn, {
    String? query,
  }) {
    final verses = _verses(hymn);
    final verse = query == null
        ? verses.first
        : verses.firstWhere(
            (item) => (item['TextoNormalizado'] as String).contains(query),
            orElse: () => verses.first,
          );
    return <String, dynamic>{
      'Id': hymn['Id'],
      'Titulo': hymn['Titulo'],
      'Texto': verse['Texto'],
    };
  }

  List<Map<String, dynamic>> _verses(Map<String, dynamic> hymn) =>
      hymn['Versos'] as List<Map<String, dynamic>>;

  List<String> _buildSearchWords(Map<String, dynamic> hymn) {
    final verses = _verses(hymn);
    final text = <String>[
      hymn['TituloNormalizado'] as String,
      ...verses.map((verse) => verse['TextoNormalizado'] as String),
    ].join(' ');
    return text
        .split(RegExp(r'[^\w]+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
  }

  String _normalize(String text) {
    return removeDiacritics(text)
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
