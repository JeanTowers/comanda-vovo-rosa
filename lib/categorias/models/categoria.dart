class Categoria {
  String? id;
  String descricao;

  Categoria({this.id, required this.descricao});

  Map<String, dynamic> toMap() => {'descricao': descricao};

  factory Categoria.fromMap(Map<String, dynamic> map, {String? docId}) =>
      Categoria(id: docId, descricao: map['descricao'] as String? ?? '');
}
