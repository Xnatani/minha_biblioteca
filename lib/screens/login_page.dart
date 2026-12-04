import 'package:flutter/material.dart';

import '../viewmodels/session_view_model.dart';

class LoginPage extends StatefulWidget {
  final SessionViewModel session;
  const LoginPage({super.key, required this.session});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _senha = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    return Scaffold(
      appBar: AppBar(title: const Text('Minha Biblioteca')),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                key: const Key('campo_email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'E-mail'),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('campo_senha'),
                controller: _senha,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Senha'),
              ),
              if (s.erro != null) ...[
                const SizedBox(height: 12),
                Text(
                  s.erro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              if (s.ocupado)
                const CircularProgressIndicator()
              else ...[
                FilledButton(
                  key: const Key('botao_entrar'),
                  onPressed: () => s.entrar(_email.text, _senha.text),
                  child: const Text('Entrar'),
                ),
                TextButton(
                  key: const Key('botao_cadastrar'),
                  onPressed: () => s.cadastrar(_email.text, _senha.text),
                  child: const Text('Criar conta'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
