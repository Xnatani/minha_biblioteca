import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'repositories/livros_repository.dart';
import 'screens/lista_page.dart';
import 'screens/login_page.dart';
import 'services/auth_service.dart';
import 'services/livros_local_source.dart';
import 'services/livros_remote_source.dart';
import 'theme/app_theme.dart';
import 'viewmodels/lista_view_model.dart';
import 'viewmodels/session_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Sem cache escondido do Firestore: o cache offline é o nosso, com origem explícita
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  runApp(
    MinhaBibliotecaApp(
      session: SessionViewModel(AuthService()),
      repositorio: LivrosRepository(
        remoto: LivrosRemoteSource(),
        local: LivrosLocalSource(),
      ),
    ),
  );
}

class MinhaBibliotecaApp extends StatelessWidget {
  final SessionViewModel session;
  final LivrosRepository repositorio;

  const MinhaBibliotecaApp({
    super.key,
    required this.session,
    required this.repositorio,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minha Biblioteca',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ListenableBuilder(
        listenable: session,
        builder: (context, _) => switch (session.status) {
          SessaoStatus.verificando => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          SessaoStatus.deslogada => LoginPage(session: session),
          SessaoStatus.autenticada => _HomeAutenticada(
            session: session,
            repositorio: repositorio,
          ),
        },
      ),
    );
  }
}

class _HomeAutenticada extends StatefulWidget {
  final SessionViewModel session;
  final LivrosRepository repositorio;
  const _HomeAutenticada({required this.session, required this.repositorio});

  @override
  State<_HomeAutenticada> createState() => _HomeAutenticadaState();
}

class _HomeAutenticadaState extends State<_HomeAutenticada> {
  late final ListaViewModel _vm = ListaViewModel(
    widget.repositorio,
    widget.session.uid!,
  );

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ListaPage(viewModel: _vm, onSair: widget.session.sair);
}
