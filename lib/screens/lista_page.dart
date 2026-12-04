import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../repositories/livros_repository.dart';
import '../viewmodels/lista_view_model.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/livro_card.dart';
import 'detalhe_page.dart';
import 'formulario_page.dart';

class ListaPage extends StatefulWidget {
  final ListaViewModel viewModel;
  final VoidCallback onSair;

  const ListaPage({super.key, required this.viewModel, required this.onSair});

  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  ListaViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_mostrarMensagem);
    _vm.carregar();
  }

  @override
  void dispose() {
    _vm.removeListener(_mostrarMensagem);
    super.dispose();
  }

  void _mostrarMensagem() {
    final msg = _vm.mensagemAcao;
    if (msg == null || !mounted) return;
    _vm.limparMensagem();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _abrirFormulario() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioPage(
          onSalvar: (livro) => _vm.salvar(livro, novo: true),
        ),
      ),
    );
  }

  Future<void> _abrirDetalhe(Livro livro) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalhePage(
          livro: livro,
          onSubstituir: (l) => _vm.salvar(l, novo: false),
          onExcluir: _vm.excluir,
        ),
      ),
    );
  }

  String _hora(DateTime? d) {
    if (d == null) return '--:--';
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Biblioteca'),
        actions: [
          IconButton(
            key: const Key('botao_sair'),
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: widget.onSair,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => switch (_vm.estado) {
          Carregando() =>
            const Center(child: CircularProgressIndicator()),
          Vazio() => const EstadoVazio(
              mensagem:
                  'Nenhum livro cadastrado ainda.\nToque em + para adicionar.',
            ),
          Erro(:final mensagem) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(mensagem, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _vm.carregar,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            ),
          Sucesso(:final livros, :final origem, :final salvoEm) => Column(
              children: [
                if (origem == Origem.cache)
                  MaterialBanner(
                    content: Text(
                        'Sem conexão. Dados salvos às ${_hora(salvoEm)}.'),
                    leading: const Icon(Icons.cloud_off),
                    actions: [
                      TextButton(
                        onPressed: _vm.carregar,
                        child: const Text('Atualizar'),
                      ),
                    ],
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _vm.carregar,
                    child: ListView.builder(
                      itemCount: livros.length,
                      itemBuilder: (context, i) => LivroCard(
                        livro: livros[i],
                        onTap: () => _abrirDetalhe(livros[i]),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario,
        tooltip: 'Adicionar livro',
        child: const Icon(Icons.add),
      ),
    );
  }
}