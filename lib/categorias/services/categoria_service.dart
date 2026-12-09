import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:comanda_vovo_rosa/categorias/models/categoria.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';

class CategoriaService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _categorias => _db.collection('categorias');

  Stream<List<Categoria>> listarTodas() {
    return _categorias
        .orderBy('descricao')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Categoria.fromMap(d.data(), docId: d.id)).toList());
  }

  Future<void> salvar(Categoria categoria) async {
    if (categoria.descricao.trim().isEmpty) throw RegraNegocioException('Informe a descrição.');
    categoria.descricao = categoria.descricao.trim();
    if (categoria.id == null) {
      await _categorias.add(categoria.toMap());
    } else {
      await _categorias.doc(categoria.id).update(categoria.toMap());
    }
  }

  // RN-10
  Future<void> excluir(Categoria categoria) async {
    final produtos = await _db.collection('produtos').where('categoriaId', isEqualTo: categoria.id).limit(1).get();
    if (produtos.docs.isNotEmpty) {
      throw RegraNegocioException('A categoria "${categoria.descricao}" tem produtos e não pode ser excluída.');
    }
    await _categorias.doc(categoria.id).delete();
  }
}
