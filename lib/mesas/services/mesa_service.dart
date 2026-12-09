import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/mesas/models/mesa.dart';

class MesaService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _mesas => _db.collection('mesas');

  Stream<List<Mesa>> listarTodas() {
    return _mesas
        .orderBy('numero')
        .snapshots()
        .map((snap) => snap.docs.map((d) => Mesa.fromMap(d.data(), docId: d.id)).toList());
  }

  Stream<List<Mesa>> listarLivres() {
    return listarTodas().map((mesas) => mesas.where((m) => m.estaLivre()).toList());
  }

  Future<void> salvar(Mesa mesa) async {
    if (mesa.numero <= 0) throw RegraNegocioException('Informe um número de mesa válido.');
    final mesmoNumero = await _mesas.where('numero', isEqualTo: mesa.numero).get();
    if (mesmoNumero.docs.any((d) => d.id != mesa.id)) {
      throw RegraNegocioException('Já existe a mesa ${mesa.numero}.');
    }
    if (mesa.id != null && mesa.status != StatusMesa.ocupada && await _temComandaAberta(mesa.id!)) {
      throw RegraNegocioException('A mesa ${mesa.numero} tem comanda aberta; feche a conta antes.');
    }
    if (mesa.id == null) {
      await _mesas.add(mesa.toMap());
    } else {
      await _mesas.doc(mesa.id).update(mesa.toMap());
    }
  }

  // RN-10
  Future<void> excluir(Mesa mesa) async {
    if (await _temComandaAberta(mesa.id!)) {
      throw RegraNegocioException('A mesa ${mesa.numero} tem comanda aberta e não pode ser excluída.');
    }
    final historico = await _db.collection('pedidos').where('mesaId', isEqualTo: mesa.id).limit(1).get();
    if (historico.docs.isNotEmpty) {
      throw RegraNegocioException('A mesa ${mesa.numero} tem pedidos no histórico; marque-a como inativa.');
    }
    await _mesas.doc(mesa.id).delete();
  }

  Future<bool> _temComandaAberta(String mesaId) async {
    final abertas = await _db
        .collection('pedidos')
        .where('mesaId', isEqualTo: mesaId)
        .where('status', isEqualTo: StatusPedido.aberto.valor)
        .limit(1)
        .get();
    return abertas.docs.isNotEmpty;
  }
}
