class Produto {
  static const limiteEstoqueBaixo = 5;

  String? id;
  String nome;
  String descricao;
  double preco;
  bool disponivel;
  int qtdeEstoque;
  String? categoriaId;

  Produto({
    this.id,
    required this.nome,
    this.descricao = '',
    required this.preco,
    this.disponivel = true,
    this.qtdeEstoque = 0,
    this.categoriaId,
  });

  bool temEstoque(int qtd) => disponivel && qtdeEstoque >= qtd;

  bool get podeSerPedido => disponivel && qtdeEstoque > 0;

  bool get estoqueBaixo => qtdeEstoque <= limiteEstoqueBaixo;

  // RN-04: zerou o estoque, sai do cardápio sozinho.
  void baixarEstoque(int qtd) {
    qtdeEstoque -= qtd;
    if (qtdeEstoque <= 0) {
      qtdeEstoque = 0;
      disponivel = false;
    }
  }

  void atualizarEstoque(int qtd) {
    qtdeEstoque = qtd;
    if (qtd == 0) disponivel = false;
  }

  void alternarDisponivel() => disponivel = !disponivel;

  Map<String, dynamic> toMap() => {
    'nome': nome,
    'descricao': descricao,
    'preco': preco,
    'disponivel': disponivel,
    'qtdeEstoque': qtdeEstoque,
    'categoriaId': categoriaId,
  };

  factory Produto.fromMap(Map<String, dynamic> map, {String? docId}) => Produto(
    id: docId,
    nome: map['nome'] as String? ?? '',
    descricao: map['descricao'] as String? ?? '',
    preco: (map['preco'] as num?)?.toDouble() ?? 0,
    disponivel: map['disponivel'] as bool? ?? true,
    qtdeEstoque: (map['qtdeEstoque'] as num?)?.toInt() ?? 0,
    categoriaId: map['categoriaId'] as String?,
  );
}
