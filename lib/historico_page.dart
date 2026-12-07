import 'package:flutter/material.dart';
import 'package:hinos/hino_page.dart';
import 'package:hinos/src/historico_hinos.dart';

class HistoricoPage extends StatefulWidget {
  const HistoricoPage({Key? key}) : super(key: key);

  @override
  State<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends State<HistoricoPage> {
  List<Map<String, dynamic>> _hinos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final itens = await HistoricoHinos.carregar();
    if (!mounted) return;
    setState(() {
      _hinos = itens;
      _carregando = false;
    });
  }

  Future<void> _abrirHino(String id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => HinoPage(args: id)),
    );
    // Atualiza a ordem ao voltar, pois o hino aberto passa a ser o primeiro.
    _carregar();
  }

  Future<void> _limparHistorico() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Limpar histórico'),
        content: const Text('Deseja remover todos os hinos do histórico?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await HistoricoHinos.limpar();
      _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          if (_hinos.isNotEmpty)
            IconButton(
              tooltip: 'Limpar histórico',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _limparHistorico,
            ),
        ],
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _hinos.isEmpty
              ? _buildEmptyState()
              : _buildLista(),
    );
  }

  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            'Nenhum hino aberto recentemente',
            style:
                TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildLista() {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView.builder(
      itemCount: _hinos.length,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      itemBuilder: (context, index) {
        final hino = _hinos[index];
        final id = hino['Id'] as String;
        final ehNovo = id.contains('N');
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            onTap: () => _abrirHino(id),
            leading: CircleAvatar(
              backgroundColor: colorScheme.primary,
              child: ehNovo
                  ? Icon(Icons.new_releases_outlined,
                      color: colorScheme.onPrimary, size: 20)
                  : Text(id,
                      style: TextStyle(
                          color: colorScheme.onPrimary, fontSize: 14)),
            ),
            title: Text(
              (hino['Titulo'] ?? '').toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              (hino['Texto'] ?? '').toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing:
                Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
          ),
        );
      },
    );
  }
}
