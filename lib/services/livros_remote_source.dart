import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/livro.dart';

class LivrosRemoteSource {
  LivrosRemoteSource({FirebaseFirestore? db})
      : _col = (db ?? FirebaseFirestore.instance).collection('livros');

  final CollectionReference<Map<String, dynamic>> _col;
  static const _limite = Duration(seconds: 8);

  Future<List<Livro>> listar(String uid) async {
    // Source.server: se estiver offline, falha de verdade (sem cache escondido)
    final snap = await _col
        .where('ownerId', isEqualTo: uid)
        .get(const GetOptions(source: Source.server))
        .timeout(_limite);
    return snap.docs.map((d) => Livro.fromMap(d.id, d.data())).toList();
  }

  Future<void> criar(Livro livro) async {
    await _col.add(livro.toMap()).timeout(_limite);
  }

  Future<void> atualizar(Livro livro) =>
      _col.doc(livro.id).update(livro.toMap()).timeout(_limite);

  Future<void> remover(String id) =>
      _col.doc(id).delete().timeout(_limite);
}