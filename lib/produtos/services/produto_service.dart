import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/produtos/models/produto.dart';

class ProdutoService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _produtos => _db.collection('produtos');

  Stream<List<Produto>> listarTodos() {
    return _produtos
        .orderBy('nome')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Produto.fromMap(d.data(), docId: d.id)).toList());
  }

  // RN-04
  Stream<List<Produto>> listarDisponiveis() {
    return listarTodos().map((lista) => lista.where((p) => p.podeSerPedido).toList());
  }

  Future<void> salvar(Produto produto) async {
    if (produto.nome.trim().isEmpty) throw RegraNegocioException('Nome, preço e estoque são obrigatórios.');
    if (produto.preco <= 0) throw RegraNegocioException('O preço precisa ser maior que zero.');
    if (produto.qtdeEstoque < 0) throw RegraNegocioException('O estoque não pode ser negativo.');
    produto.nome = produto.nome.trim();
    produto.descricao = produto.descricao.trim();
    if (produto.qtdeEstoque == 0) produto.disponivel = false;
    if (produto.id == null) {
      await _produtos.add(produto.toMap());
    } else {
      await _produtos.doc(produto.id).update(produto.toMap());
    }
  }

  Future<void> atualizarEstoque(Produto produto, int novaQtde) async {
    if (novaQtde < 0) throw RegraNegocioException('O estoque não pode ser negativo.');
    final voltouAoEstoque = produto.qtdeEstoque == 0 && novaQtde > 0;
    produto.atualizarEstoque(novaQtde);
    if (voltouAoEstoque) produto.disponivel = true;
    await _produtos.doc(produto.id).update({'qtdeEstoque': produto.qtdeEstoque, 'disponivel': produto.disponivel});
  }

  Future<void> alternarDisponivel(Produto produto) async {
    if (!produto.disponivel && produto.qtdeEstoque == 0) {
      throw RegraNegocioException('Informe o estoque antes de liberar "${produto.nome}" para venda.');
    }
    produto.alternarDisponivel();
    await _produtos.doc(produto.id).update({'disponivel': produto.disponivel});
  }

  // RN-10
  Future<void> excluir(Produto produto) async {
    final itens = await _db.collection('itens').where('produtoId', isEqualTo: produto.id).limit(1).get();
    if (itens.docs.isNotEmpty) {
      throw RegraNegocioException(
        'Existem pedidos com "${produto.nome}"; ele não pode ser excluído. Marque como indisponível.',
      );
    }
    await _produtos.doc(produto.id).delete();
  }
}
