import 'package:minha_biblioteca/models/livro.dart';
import 'package:minha_biblioteca/repositories/livros_repository.dart';
import 'package:minha_biblioteca/services/livros_local_source.dart';
import 'package:minha_biblioteca/services/livros_remote_source.dart';

/// Repositório controlado pelos testes: nada de Firebase nem de rede.
class RepositorioFalso implements LivrosRepository {
  Future<ResultadoLista> Function() aoListar = () async =>
      const ResultadoLista([], Origem.servidor);

  RepositorioFalha? falhaAoCriar;
  int chamadasListar = 0;
  final List<Livro> criados = [];
  final List<String> removidos = [];

  @override
  LivrosRemoteSource get remoto => throw UnimplementedError();

  @override
  LivrosLocalSource get local => throw UnimplementedError();

  @override
  Future<ResultadoLista> listar(String uid) {
    chamadasListar++;
    return aoListar();
  }

  @override
  Future<void> criar(String uid, Livro livro) async {
    final falha = falhaAoCriar;
    if (falha != null) throw falha;
    criados.add(livro);
  }

  @override
  Future<void> atualizar(String uid, Livro livro) async {}

  @override
  Future<void> remover(String id) async {
    removidos.add(id);
  }
}
