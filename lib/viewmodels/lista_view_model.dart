import 'package:flutter/foundation.dart';

import '../models/livro.dart';
import '../repositories/livros_repository.dart';
import '../services/imagem_service.dart';

sealed class ListaEstado {
  const ListaEstado();
}

class Carregando extends ListaEstado {
  const Carregando();
}

class Vazio extends ListaEstado {
  const Vazio();
}

class Sucesso extends ListaEstado {
  const Sucesso(this.livros, this.origem, this.salvoEm);
  final List<Livro> livros;
  final Origem origem;
  final DateTime? salvoEm;
}

class Erro extends ListaEstado {
  const Erro(this.mensagem);
  final String mensagem;
}

class ListaViewModel extends ChangeNotifier {
  ListaViewModel(this._repo, this.uid, {ImagemService? imagens})
      : _imagens = imagens ?? ImagemService();

  final LivrosRepository _repo;
  final ImagemService _imagens;
  final String uid;

  ListaEstado estado = const Carregando();
  String? mensagemAcao;

  int _requisicao = 0;
  bool _descartado = false;

  Future<void> carregar() async {
    final id = ++_requisicao;
    estado = const Carregando();
    _avisar();
    try {
      final r = await _repo.listar(uid);
      if (id != _requisicao) return; // resposta antiga é ignorada
      estado = r.livros.isEmpty
          ? const Vazio()
          : Sucesso(r.livros, r.origem, r.salvoEm);
    } on RepositorioFalha catch (e) {
      if (id != _requisicao) return;
      estado = Erro(e.mensagem);
    }
    _avisar();
  }

  Future<void> salvar(Livro livro, {required bool novo}) async {
    try {
      if (novo) {
        await _repo.criar(uid, livro);
      } else {
        await _repo.atualizar(uid, livro);
      }
      await carregar();
    } on RepositorioFalha catch (e) {
      mensagemAcao = e.mensagem;
      _avisar();
    }
  }

  Future<void> excluir(Livro livro) async {
    try {
      await _repo.remover(livro.id);
      // Privacidade: a foto some do aparelho junto com o livro
      await _imagens.remover(livro.capaPath);
      await carregar();
    } on RepositorioFalha catch (e) {
      mensagemAcao = e.mensagem;
      _avisar();
    }
  }

  void limparMensagem() => mensagemAcao = null;

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}