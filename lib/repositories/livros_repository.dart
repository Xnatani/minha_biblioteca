import '../models/livro.dart';
import '../services/livros_local_source.dart';
import '../services/livros_remote_source.dart';

enum Origem { servidor, cache }

class ResultadoLista {
  const ResultadoLista(this.livros, this.origem, [this.salvoEm]);
  final List<Livro> livros;
  final Origem origem;
  final DateTime? salvoEm;
}

class RepositorioFalha implements Exception {
  const RepositorioFalha(this.mensagem);
  final String mensagem;
  @override
  String toString() => mensagem;
}

class LivrosRepository {
  LivrosRepository({required this.remoto, required this.local});

  final LivrosRemoteSource remoto;
  final LivrosLocalSource local;

  Future<ResultadoLista> listar(String uid) async {
    try {
      final livros = await remoto.listar(uid);
      await local.salvar(uid, livros);
      return ResultadoLista(livros, Origem.servidor);
    } on Exception {
      final cache = await local.ler(uid);
      if (cache != null) {
        return ResultadoLista(cache.livros, Origem.cache, cache.salvoEm);
      }
      throw const RepositorioFalha(
        'Não foi possível carregar seus livros. Verifique a conexão.',
      );
    }
  }

  Future<void> criar(String uid, Livro livro) =>
      _escrever(() => remoto.criar(livro.copyWith(ownerId: uid)));

  Future<void> atualizar(String uid, Livro livro) =>
      _escrever(() => remoto.atualizar(livro.copyWith(ownerId: uid)));

  Future<void> remover(String id) => _escrever(() => remoto.remover(id));

  Future<void> _escrever(Future<void> Function() acao) async {
    try {
      await acao();
    } on Exception {
      throw const RepositorioFalha(
        'Não foi possível salvar. Verifique a conexão e tente novamente.',
      );
    }
  }
}
