import 'package:firebase_auth/firebase_auth.dart';

class AuthFalha implements Exception {
  final String mensagem;
  const AuthFalha(this.mensagem);
  @override
  String toString() => mensagem;
}

class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> get mudancas => _auth.authStateChanges();
  User? get usuario => _auth.currentUser;

  Future<void> entrar(String email, String senha) => _executar(
    () =>
        _auth.signInWithEmailAndPassword(email: email.trim(), password: senha),
  );

  Future<void> cadastrar(String email, String senha) => _executar(
    () => _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    ),
  );

  Future<void> sair() => _auth.signOut();

  Future<void> _executar(Future<void> Function() acao) async {
    try {
      await acao();
    } on FirebaseAuthException catch (e) {
      throw AuthFalha(_traduzir(e.code));
    }
  }

  String _traduzir(String codigo) {
    switch (codigo) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha precisa ter ao menos 6 caracteres.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Não foi possível concluir. Tente novamente.';
    }
  }
}
