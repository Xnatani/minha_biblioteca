import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:minha_biblioteca/main.dart' as app;

// Conta dedicada a testes (sem dados reais). Se ainda não existir,
// o próprio teste a cria pela tela "Criar conta".
const emailTeste = 'e2e.teste@example.com';
const senhaTeste = 'Teste@12345';

Future<bool> aparece(
  WidgetTester tester,
  Finder finder, {
  int segundos = 25,
}) async {
  final limite = DateTime.now().add(Duration(seconds: segundos));
  while (DateTime.now().isBefore(limite)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return true;
  }
  return false;
}

Future<void> esperarPor(
  WidgetTester tester,
  Finder finder, {
  int segundos = 25,
}) async {
  if (!await aparece(tester, finder, segundos: segundos)) {
    throw TestFailure('Não encontrou $finder em ${segundos}s');
  }
}

Future<void> esperarSumir(
  WidgetTester tester,
  Finder finder, {
  int segundos = 25,
}) async {
  final limite = DateTime.now().add(Duration(seconds: segundos));
  while (DateTime.now().isBefore(limite)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isEmpty) return;
  }
  throw TestFailure('$finder continuou na tela após ${segundos}s');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login, cria livro, reencontra, remove e faz logout', (
    tester,
  ) async {
    final titulo = 'E2E - revisar ${DateTime.now().millisecondsSinceEpoch}';
    final campoEmail = find.byKey(const Key('campo_email'));
    final botaoSair = find.byKey(const Key('botao_sair'));
    final campoTitulo = find.byKey(const Key('campo_titulo'));
    // O livro dentro do card da lista (e não o texto digitado no formulário)
    final itemNaLista = find.descendant(
      of: find.byType(ListTile),
      matching: find.text(titulo),
    );

    await app.main();

    // Pode abrir já logado (sessão restaurada) ou no login
    await esperarPor(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w.key == const Key('campo_email') ||
            w.key == const Key('botao_sair'),
      ),
    );
    if (botaoSair.evaluate().isNotEmpty) {
      await tester.tap(botaoSair);
      await esperarPor(tester, campoEmail);
    }

    // Login (se a conta de teste não existir, cria e entra)
    await tester.enterText(campoEmail, emailTeste);
    await tester.enterText(find.byKey(const Key('campo_senha')), senhaTeste);
    await tester.tap(find.byKey(const Key('botao_entrar')));
    if (!await aparece(tester, botaoSair, segundos: 12)) {
      await esperarPor(tester, find.byKey(const Key('botao_cadastrar')));
      await tester.tap(find.byKey(const Key('botao_cadastrar')));
    }
    await esperarPor(tester, botaoSair);

    // Criar livro
    await esperarPor(tester, find.byType(FloatingActionButton));
    await tester.tap(find.byType(FloatingActionButton));
    await esperarPor(tester, campoTitulo);
    await tester.enterText(campoTitulo, titulo);
    await tester.enterText(find.byKey(const Key('campo_autor')), 'Autor E2E');
    final salvar = find.byKey(const Key('botao_salvar'));
    await tester.ensureVisible(salvar);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(salvar);

    // Espera o formulário fechar e o livro aparecer na lista
    await esperarSumir(tester, campoTitulo);
    await esperarPor(tester, itemNaLista);
    expect(itemNaLista, findsOneWidget);

    // Abrir o detalhe e remover
    await tester.tap(itemNaLista);
    await esperarPor(tester, find.byTooltip('Excluir livro'));
    await tester.tap(find.byTooltip('Excluir livro'));
    await esperarPor(tester, find.text('Excluir livro?'));
    await tester.tap(find.text('Excluir'));

    // Volta para a lista e o livro some
    await esperarPor(tester, botaoSair);
    await esperarSumir(tester, find.text(titulo));
    expect(find.text(titulo), findsNothing);

    // Logout
    await tester.tap(botaoSair);
    await esperarPor(tester, campoEmail);
  });
}
