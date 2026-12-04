import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/livro.dart';

class CacheLivros {
  const CacheLivros(this.livros, this.salvoEm);
  final List<Livro> livros;
  final DateTime salvoEm;
}

class LivrosLocalSource {
  String _chave(String uid) => 'livros_cache_$uid';

  Future<void> salvar(String uid, List<Livro> livros) async {
    final prefs = await SharedPreferences.getInstance();
    final dados = {
      'salvoEm': DateTime.now().toIso8601String(),
      'livros': livros.map((l) => l.toJson()).toList(),
    };
    await prefs.setString(_chave(uid), jsonEncode(dados));
  }

  Future<CacheLivros?> ler(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final bruto = prefs.getString(_chave(uid));
    if (bruto == null) return null;
    try {
      final mapa = jsonDecode(bruto) as Map<String, dynamic>;
      final livros = (mapa['livros'] as List)
          .map((e) => Livro.fromJson(e as Map<String, dynamic>))
          .toList();
      return CacheLivros(livros, DateTime.parse(mapa['salvoEm'] as String));
    } catch (_) {
      return null; // cache corrompido é tratado como ausente
    }
  }
}
