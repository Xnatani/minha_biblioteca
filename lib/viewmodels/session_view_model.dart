import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

enum SessaoStatus { verificando, autenticada, deslogada }

class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this._auth) {
    _sub = _auth.mudancas.listen((user) {
      uid = user?.uid;
      status = user == null
          ? SessaoStatus.deslogada
          : SessaoStatus.autenticada;
      notifyListeners();
    });
  }

  final AuthService _auth;
  StreamSubscription? _sub;

  SessaoStatus status = SessaoStatus.verificando;
  String? uid;
  bool ocupado = false;
  String? erro;

  Future<void> entrar(String email, String senha) =>
      _rodar(() => _auth.entrar(email, senha));

  Future<void> cadastrar(String email, String senha) =>
      _rodar(() => _auth.cadastrar(email, senha));

  Future<void> sair() => _auth.sair();

  Future<void> _rodar(Future<void> Function() acao) async {
    ocupado = true;
    erro = null;
    notifyListeners();
    try {
      await acao();
    } on AuthFalha catch (e) {
      erro = e.mensagem;
    } finally {
      ocupado = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}