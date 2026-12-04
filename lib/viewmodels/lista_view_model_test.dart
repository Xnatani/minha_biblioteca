import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/models/livro.dart';
import 'package:minha_biblioteca/repositories/livros_repository.dart';
import 'package:minha_biblioteca/viewmodels/lista_view_model.dart';

import '../helpers/repositorio_falso.dart';

const livroA = Livro(
  id: 'a',
  titulo: 'Livro A',
  autor: 'Autor A',
  situacao: 'Lendo',
);

const livroB = Livro(
  id: 'b',
  titulo: 'Livro B',
  autor: 'Autor B',
  situacao: 'Concluído',
);

void main() {
  late RepositorioFalso repo;

  ListaViewModel criarVm() {
    final vm = ListaViewModel(repo, 'uid-1');
    addTearDown(vm.dispose);
    return vm;
  }

  setUp(() {
    repo = RepositorioFalso();
  });

  test('começa no estado Carregando', () {
    final vm = criarVm();
    expect(vm.estado, isA<Carregando>());
  });

  test('lista vazia vira o estado Vazio', () async {
    final vm = criarVm();
    await vm.carregar();
    expect(vm.estado, isA<Vazio>());
  });

  test('falha vira Erro e o retry leva a Sucesso', () async {
    final vm = criarVm();
    final transicoes = <Type>[];
    vm.addListener(() => transicoes.add(vm.estado.runtimeType));

    repo.aoListar = () async => throw const RepositorioFalha('Sem rede');
    await vm.carregar();
    expect(vm.estado, isA<Erro>());
    expect((vm.estado as Erro).mensagem, 'Sem rede');

    repo.aoListar =
        () async => const ResultadoLista([livroA], Origem.servidor);
    await vm.carregar();
    expect(vm.estado, isA<Sucesso>());
    expect((vm.estado as Sucesso).livros, [livroA]);

    expect(transicoes, [Carregando, Erro, Carregando, Sucesso]);
  });

  test('dados vindos do cache informam a origem e a hora', () async {
    final vm = criarVm();
    final hora = DateTime(2026, 12, 3, 14, 32);
    repo.aoListar = () async => ResultadoLista([livroA], Origem.cache, hora);

    await vm.carregar();

    final estado = vm.estado as Sucesso;
    expect(estado.origem, Origem.cache);
    expect(estado.salvoEm, hora);
  });

  test('resposta antiga não sobrescreve a busca mais nova', () async {
    final vm = criarVm();
    final c1 = Completer<ResultadoLista>();
    final c2 = Completer<ResultadoLista>();
    final fila = [c1, c2];
    repo.aoListar = () => fila.removeAt(0).future;

    final f1 = vm.carregar(); // busca antiga
    final f2 = vm.carregar(); // busca nova

    c2.complete(const ResultadoLista([livroB], Origem.servidor));
    await f2;
    c1.complete(const ResultadoLista([livroA], Origem.servidor));
    await f1; // a resposta antiga chega por último

    final estado = vm.estado as Sucesso;
    expect(estado.livros.map((l) => l.titulo), ['Livro B']);
  });

  test('salvar com sucesso cria o livro e recarrega a lista', () async {
    final vm = criarVm();
    await vm.salvar(livroA, novo: true);

    expect(repo.criados, [livroA]);
    expect(repo.chamadasListar, 1);
    expect(vm.mensagemAcao, isNull);
  });

  test('falha ao salvar gera mensagem e não recarrega', () async {
    final vm = criarVm();
    repo.falhaAoCriar = const RepositorioFalha('Não foi possível salvar.');

    await vm.salvar(livroA, novo: true);

    expect(vm.mensagemAcao, 'Não foi possível salvar.');
    expect(repo.chamadasListar, 0);
  });

  test('excluir remove no repositório e recarrega', () async {
    final vm = criarVm();
    await vm.excluir(livroA);

    expect(repo.removidos, ['a']);
    expect(repo.chamadasListar, 1);
  });
}