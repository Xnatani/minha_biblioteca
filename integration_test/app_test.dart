import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:minha_biblioteca/main.dart' as app;

// Conta dedicada a testes (sem dados reais). Crie-a antes no
// Firebase Console: Authentication > Users > Add user.
const emailTeste = 'e2e.teste@example.com';
const senhaTeste = 'Teste@12345';

Future<void> esperarPor(
  WidgetTester tester,
  Finder finder, {
  int segundos = 25,
}) async {
  final limite = DateTime.now().add(Duration(seconds: segundos));
  while (DateTime.now().isBefore(limite)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Não encontrou $finder em ${segundos}s');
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

    // Login
    await tester.enterText(campoEmail, emailTeste);
    await tester.enterText(find.byKey(const Key('campo_senha')), senhaTeste);
    await tester.tap(find.byKey(const Key('botao_entrar')));
    await esperarPor(tester, botaoSair);

    // Criar livro
    await esperarPor(tester, find.byType(FloatingActionButton));
    await tester.tap(find.byType(FloatingActionButton));
    await esperarPor(tester, find.byKey(const Key('campo_titulo')));
    await tester.enterText(find.byKey(const Key('campo_titulo')), titulo);
    await tester.enterText(find.byKey(const Key('campo_autor')), 'Autor E2E');
    final salvar = find.byKey(const Key('botao_salvar'));
    await tester.ensureVisible(salvar);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(salvar);

    // Reencontrar na lista
    await esperarPor(tester, find.text(titulo));
    expect(find.text(titulo), findsOneWidget);

    // Remover
    await tester.tap(find.text(titulo));
    await esperarPor(tester, find.byTooltip('Excluir livro'));
    await tester.tap(find.byTooltip('Excluir livro'));
    await esperarPor(tester, find.text('Excluir livro?'));
    await tester.tap(find.text('Excluir'));
    await esperarSumir(tester, find.text(titulo));
    expect(find.text(titulo), findsNothing);

    // Logout
    await esperarPor(tester, botaoSair);
    await tester.tap(botaoSair);
    await esperarPor(tester, campoEmail);
  });
}
