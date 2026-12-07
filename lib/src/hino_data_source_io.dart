import 'dart:io';

import 'package:diacritic/diacritic.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import 'hino_data_source.dart';

HinoDataSource createPlatformHinoDataSource() => HinoSqliteDataSource();

class HinoSqliteDataSource implements HinoDataSource {
  static const _databaseName = 'hinos.db';

  Database? _database;

  Future<Database> get database async =>
      _database ??= await _openDatabaseFromAssets();

  Future<Database> _openDatabaseFromAssets() async {
    final DatabaseFactory factory;
    final String dbDir;

    if (Platform.isWindows) {
      sqfliteFfiInit();
      factory = databaseFactoryFfi;
      final appSupportDir = await getApplicationSupportDirectory();
      dbDir = join(appSupportDir.path, 'databases');
    } else {
      factory = databaseFactory;
      dbDir = await getDatabasesPath();
    }

    await Directory(dbDir).create(recursive: true);
    final dbPath = join(dbDir, _databaseName);

    final prefs = await SharedPreferences.getInstance();
    final savedVersion = prefs.getString('dbVersion');
    final packageInfo = await PackageInfo.fromPlatform();
    final appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    final dbExists = await File(dbPath).exists();

    if (!dbExists || savedVersion != appVersion) {
      final data = await rootBundle.load('assets/db/$_databaseName');
      final bytes = data.buffer.asUint8List();
      await File(dbPath).writeAsBytes(bytes, flush: true);
      await prefs.setString('dbVersion', appVersion);
    }

    return factory.openDatabase(dbPath);
  }

  @override
  Future<List<Map<String, dynamic>>> searchById(String id) async {
    final db = await database;
    return db.rawQuery(
      'select Hino.Id, Hino.Titulo, (select Texto from Verso where IdHino = Hino.Id ORDER BY Verso.Estrofe, Verso.Ordem LIMIT 1) as Texto from Hino where Hino.Id LIKE ? and Hino.Categoria != ? and length(Hino.Id) = length(?) + 1 ORDER BY Hino.Ordem LIMIT 4',
      ['%$id', 'N', id],
    );
  }

  @override
  Future<List<Map<String, dynamic>>> searchByText(String valor) async {
    final db = await database;
    valor = _normalizar(valor);
    final ftsQuery = valor
        .split(' ')
        .where((termo) => termo.isNotEmpty)
        .map((termo) => '$termo*')
        .join(' ');

    if (ftsQuery.isEmpty) return [];

    return db.rawQuery('''
        SELECT Hino.Id,
               Hino.Titulo,
               COALESCE(
                 (SELECT Verso.Texto
                    FROM Verso
                   WHERE Verso.IdHino = Hino.Id
                     AND Verso.TextoNormalizado LIKE ?
                   ORDER BY Verso.Estrofe, Verso.Ordem
                   LIMIT 1),
                 (SELECT Verso.Texto
                    FROM Verso
                   WHERE Verso.IdHino = Hino.Id
                   ORDER BY Verso.Estrofe, Verso.Ordem
                   LIMIT 1)
               ) AS Texto
          FROM Hino
         WHERE Hino.rowid IN (
                 SELECT rowid
                   FROM HinoPesquisa
                  WHERE HinoPesquisa MATCH ?
               )
            OR lower(Hino.Id) = ?
         ORDER BY CASE WHEN lower(Hino.Id) = ? THEN 0 ELSE 1 END,
                  Hino.Ordem
         LIMIT 12
        ''', ['%$valor%', ftsQuery, valor, valor]);
  }

  @override
  Future<List<Map<String, dynamic>>> searchByCategoria(String valor) async {
    final db = await database;
    return db.rawQuery(
      'select Hino.Id, Verso.IdHino, Hino.Titulo, Verso.Coro, Verso.Ordem, Verso.Texto from Hino inner join Verso on Verso.IdHino = Hino.Id and Verso.Estrofe = 1 and Verso.Ordem = 1 where Hino.Categoria = ? ORDER BY Hino.Ordem',
      [valor],
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getVersos(String id) async {
    final db = await database;
    return db.rawQuery(
      'select Verso.IdHino, Hino.Titulo, Verso.Coro, Verso.Ordem, Verso.Texto, Verso.Estrofe from Hino inner join Verso on Verso.IdHino = Hino.Id where Hino.Id = ? ORDER BY Verso.Estrofe, Verso.Ordem',
      [id],
    );
  }

  @override
  Future<String?> getIdAdjacente(String id, bool proximo) async {
    final db = await database;
    final operador = proximo ? '>' : '<';
    final direcao = proximo ? 'ASC' : 'DESC';
    final resultado = await db.rawQuery(
      'select Id from Hino where Ordem $operador (select Ordem from Hino where Id = ?) ORDER BY Ordem $direcao LIMIT 1',
      [id],
    );
    if (resultado.isEmpty) return null;
    return resultado.first['Id'] as String?;
  }

  String _normalizar(String texto) {
    return removeDiacritics(texto)
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
