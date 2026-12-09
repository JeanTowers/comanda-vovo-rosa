import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:comanda_vovo_rosa/commons/mensagens.dart';

class DadosExemploService {
  final _db = FirebaseFirestore.instance;

  static const _cardapio = {
    'Bebidas quentes': [
      ('Café Preto', 'Café coado tradicional', 5.00, 50),
      ('Café com Leite', 'Café com leite quente', 6.50, 40),
      ('Cappuccino', 'Cappuccino cremoso', 8.00, 30),
    ],
    'Bebidas geladas': [
      ('Suco Natural', 'Suco de frutas frescas', 9.00, 35),
      ('Vitamina', 'Vitamina de frutas com leite', 11.00, 25),
    ],
    'Salgados': [
      ('Pão na Chapa', 'Pão francês tostado na manteiga', 7.00, 25),
      ('Misto Quente', 'Pão com queijo e presunto', 10.00, 20),
      ('Tapioca', 'Tapioca com recheio a escolher', 12.00, 15),
      ('Pão de Queijo', 'Porção com 4 unidades', 9.50, 4),
    ],
    'Doces': [('Bolo Caseiro', 'Fatia de bolo da casa', 8.50, 12)],
  };

  Future<String> popular() async {
    final jaTem = await _db.collection('produtos').limit(1).get();
    if (jaTem.docs.isNotEmpty) {
      throw RegraNegocioException('Já existem produtos cadastrados; os dados de exemplo não foram carregados.');
    }
    final batch = _db.batch();
    var produtos = 0;
    for (final entrada in _cardapio.entries) {
      final categoriaRef = _db.collection('categorias').doc();
      batch.set(categoriaRef, {'descricao': entrada.key});
      for (final (nome, descricao, preco, estoque) in entrada.value) {
        batch.set(_db.collection('produtos').doc(), {
          'nome': nome,
          'descricao': descricao,
          'preco': preco,
          'qtdeEstoque': estoque,
          'disponivel': true,
          'categoriaId': categoriaRef.id,
        });
        produtos++;
      }
    }
    final mesasExistentes = await _db.collection('mesas').limit(1).get();
    var mesas = 0;
    if (mesasExistentes.docs.isEmpty) {
      for (var n = 1; n <= 8; n++) {
        batch.set(_db.collection('mesas').doc(), {'numero': n, 'status': 'LIVRE'});
        mesas++;
      }
    }
    await batch.commit();
    return '${_cardapio.length} categorias, $produtos produtos e $mesas mesas criados.';
  }
}
