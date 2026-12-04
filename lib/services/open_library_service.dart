import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class SugestaoLivro {
  const SugestaoLivro(this.titulo, this.autor);
  final String titulo;
  final String autor;
}

class ServicoFalha implements Exception {
  const ServicoFalha(this.mensagem);
  final String mensagem;
  @override
  String toString() => mensagem;
}

class OpenLibraryService {
  OpenLibraryService({http.Client? cliente})
      : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  Future<List<SugestaoLivro>> buscar(String termo) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': termo,
      'limit': '5',
      'fields': 'title,author_name',
    });
    try {
      final resp = await _cliente.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) {
        throw const ServicoFalha('Serviço de busca indisponível no momento.');
      }
      final dados = jsonDecode(utf8.decode(resp.bodyBytes));
      final docs = (dados as Map<String, dynamic>)['docs'] as List;
      return docs.map(_converter).whereType<SugestaoLivro>().toList();
    } on ServicoFalha {
      rethrow;
    } on TimeoutException {
      throw const ServicoFalha('A busca demorou demais. Tente novamente.');
    } on SocketException {
      throw const ServicoFalha('Sem conexão com a internet.');
    } on http.ClientException {
      throw const ServicoFalha('Sem conexão com a internet.');
    } on FormatException {
      throw const ServicoFalha('Resposta inválida do serviço de busca.');
    } on TypeError {
      throw const ServicoFalha('Resposta inválida do serviço de busca.');
    }
  }

  SugestaoLivro? _converter(dynamic e) {
    if (e is! Map<String, dynamic>) return null;
    final titulo = e['title'];
    if (titulo is! String || titulo.trim().isEmpty) return null;
    final autores = e['author_name'];
    final autor = (autores is List && autores.isNotEmpty)
        ? autores.first.toString()
        : 'Autor desconhecido';
    return SugestaoLivro(titulo.trim(), autor);
  }
}