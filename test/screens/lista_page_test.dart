import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_biblioteca/models/livro.dart';
import 'package:minha_biblioteca/repositories/livros_repository.dart';
import 'package:minha_biblioteca/screens/lista_page.dart';
import 'package:minha_biblioteca/viewmodels/lista_view_model.dart';

import '../helpers/repositorio_falso.dart';

const livroA = Livro(
  id: 'a',
  titulo: 'Livro A',
  autor: 'Autor A',
  situacao: 'Lendo',
);

void main() {
  late RepositorioFalso repo;

  Widget montar(ListaViewModel vm) {
    addTearDown(vm.dispose);
    return MaterialApp(home: ListaPage(viewModel: vm, onSair: () {}));
  }

  setUp(() {
    repo = RepositorioFalso();
  });

  testWidgets('mostra o indicador enquanto carrega e depois a lista',
      (tester) async {
    final espera = Completer<ResultadoLista>();
    repo.aoListar = () => espera.future;

    await tester.pumpWidget(montar(ListaViewModel(repo, 'uid-1')));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    espera.complete(const ResultadoLista([livroA], Origem.servidor));
    await tester.pumpAndSettle();

    expect(find.text('Livro A'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('lista vazia mostra a mensagem de estado vazio',
      (tester) async {
    await tester.pumpWidget(montar(ListaViewModel(repo, 'uid-1')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Nenhum livro cadastrado'), findsOneWidget);
  });

  testWidgets('erro mostra mensagem e o botão Tentar novamente se recupera',
      (tester) async {
    repo.aoListar = () async =>
        throw const RepositorioFalha('Não foi possível carregar seus livros.');

    await tester.pumpWidget(montar(ListaViewModel(repo, 'uid-1')));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível carregar seus livros.'),
        findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);

    repo.aoListar =
        () async => const ResultadoLista([livroA], Origem.servidor);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Livro A'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsNothing);
  });

  testWidgets('dados do cache aparecem com o aviso de desatualizados',
      (tester) async {
    repo.aoListar = () async => ResultadoLista(
          [livroA],
          Origem.cache,
          DateTime(2026, 12, 3, 14, 32),
        );

    await tester.pumpWidget(montar(ListaViewModel(repo, 'uid-1')));
    await tester.pumpAndSettle();

    expect(find.text('Sem conexão. Dados salvos às 14:32.'), findsOneWidget);
    expect(find.text('Livro A'), findsOneWidget);
  });
}