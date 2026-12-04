class Livro {
  final String id;
  final String titulo;
  final String autor;
  final String situacao;
  final String ownerId;
  final String? capaPath;

  const Livro({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.situacao,
    this.ownerId = '',
    this.capaPath,
  });

  Livro copyWith({
    String? titulo,
    String? autor,
    String? situacao,
    String? ownerId,
    String? capaPath,
    bool removerCapa = false,
  }) {
    return Livro(
      id: id,
      titulo: titulo ?? this.titulo,
      autor: autor ?? this.autor,
      situacao: situacao ?? this.situacao,
      ownerId: ownerId ?? this.ownerId,
      capaPath: removerCapa ? null : (capaPath ?? this.capaPath),
    );
  }

  // Firestore: o id fica no documento, não nos campos
  Map<String, dynamic> toMap() => {
        'titulo': titulo,
        'autor': autor,
        'situacao': situacao,
        'ownerId': ownerId,
        'capaPath': capaPath,
      };

  factory Livro.fromMap(String id, Map<String, dynamic> map) => Livro(
        id: id,
        titulo: (map['titulo'] ?? '') as String,
        autor: (map['autor'] ?? '') as String,
        situacao: (map['situacao'] ?? '') as String,
        ownerId: (map['ownerId'] ?? '') as String,
        capaPath: map['capaPath'] as String?,
      );

  // Cache local: aqui o id vai junto no JSON
  Map<String, dynamic> toJson() => {'id': id, ...toMap()};

  factory Livro.fromJson(Map<String, dynamic> json) =>
      Livro.fromMap(json['id'] as String, json);
}