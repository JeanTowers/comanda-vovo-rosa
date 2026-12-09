import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/streams.dart';
import 'package:comanda_vovo_rosa/mesas/models/mesa.dart';
import 'package:comanda_vovo_rosa/pedidos/models/pedido.dart';
import 'package:comanda_vovo_rosa/pedidos/models/pedido_produto.dart';
import 'package:comanda_vovo_rosa/produtos/models/produto.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';

class ItemCarrinho {
  ItemCarrinho(this.produto, {this.quantidade = 1, this.observacao = ''});
  final Produto produto;
  int quantidade;
  String observacao;
}

class ComandaCliente {
  ComandaCliente(this.cliente, this.pedidos, this.itens);
  final String cliente;
  final List<Pedido> pedidos;
  final List<PedidoProduto> itens;

  double get total => Pedido.calcularTotal(itens);
}

class ComandaCozinha {
  ComandaCozinha(this.pedidoId, this.itens);
  final String pedidoId;
  final List<PedidoProduto> itens;

  int get mesaNumero => itens.first.mesaNumero;
  String get cliente => itens.first.cliente;
  DateTime? get chegada => itens.first.dataPedido;

  // RN-07
  bool get podeEntregar => itens.every((i) => i.status == StatusItem.pronto);
}

class PedidoService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _pedidos => _db.collection('pedidos');
  CollectionReference<Map<String, dynamic>> get _itens => _db.collection('itens');
  CollectionReference<Map<String, dynamic>> get _produtos => _db.collection('produtos');
  CollectionReference<Map<String, dynamic>> get _mesas => _db.collection('mesas');

  Future<Pedido?> buscarAberto(String mesaId, String cliente) async {
    final snap = await _pedidos
        .where('mesaId', isEqualTo: mesaId)
        .where('status', isEqualTo: StatusPedido.aberto.valor)
        .get();
    final chave = Pedido.chaveCliente(cliente);
    for (final doc in snap.docs) {
      final pedido = Pedido.fromMap(doc.data(), docId: doc.id);
      if (pedido.clienteChave == chave) return pedido;
    }
    return null;
  }

  // UC01. Estoque é conferido e baixado dentro de uma transação para que dois
  // garçons pedindo o último item ao mesmo tempo não deixem o estoque negativo.
  Future<bool> abrirComanda({
    required Mesa? mesa,
    required String cliente,
    required int qtdePessoas,
    required Usuario garcom,
    required List<ItemCarrinho> carrinho,
  }) async {
    if (mesa == null || cliente.trim().isEmpty || carrinho.isEmpty) {
      throw RegraNegocioException('Mesa, nome do cliente e ao menos um item são obrigatórios.');
    }
    if (qtdePessoas < 1) throw RegraNegocioException('A quantidade de pessoas deve ser pelo menos 1.');
    if (!mesa.aceitaPedido) throw RegraNegocioException('A mesa ${mesa.numero} está inativa.');

    // RN-03
    final existente = await buscarAberto(mesa.id!, cliente);

    final porProduto = <String, int>{};
    for (final item in carrinho) {
      if (item.quantidade < 1) throw RegraNegocioException('Quantidade inválida para ${item.produto.nome}.');
      porProduto.update(item.produto.id!, (q) => q + item.quantidade, ifAbsent: () => item.quantidade);
    }

    await _db.runTransaction((tx) async {
      final atuais = <String, Produto>{};
      for (final id in porProduto.keys) {
        final doc = await tx.get(_produtos.doc(id));
        if (!doc.exists) throw RegraNegocioException('Um produto do pedido não existe mais.');
        atuais[id] = Produto.fromMap(doc.data()!, docId: doc.id);
      }

      for (final entrada in porProduto.entries) {
        final produto = atuais[entrada.key]!;
        if (!produto.temEstoque(entrada.value)) {
          throw RegraNegocioException(
            produto.qtdeEstoque == 0 || !produto.disponivel
                ? '⚠️ ${produto.nome} está sem estoque no momento'
                : '⚠️ ${produto.nome} tem apenas ${produto.qtdeEstoque} unidade(s) em estoque',
          );
        }
      }

      final pedidoRef = existente != null ? _pedidos.doc(existente.id) : _pedidos.doc();
      if (existente == null) {
        final novo = Pedido(
          mesaId: mesa.id!,
          mesaNumero: mesa.numero,
          usuarioId: garcom.id!,
          garcomNome: garcom.nome,
          cliente: cliente,
          qtdePessoas: qtdePessoas,
        );
        tx.set(pedidoRef, novo.toMap());
      }

      for (final item in carrinho) {
        final registro = PedidoProduto(
          pedidoId: pedidoRef.id,
          produtoId: item.produto.id!,
          produtoNome: item.produto.nome,
          precoUnitario: atuais[item.produto.id]!.preco,
          quantidade: item.quantidade,
          observacao: item.observacao,
          mesaNumero: mesa.numero,
          cliente: existente?.cliente ?? cliente.trim(),
        );
        tx.set(_itens.doc(), registro.toMap());
      }

      for (final entrada in porProduto.entries) {
        final produto = atuais[entrada.key]!..baixarEstoque(entrada.value);
        tx.update(_produtos.doc(produto.id), {'qtdeEstoque': produto.qtdeEstoque, 'disponivel': produto.disponivel});
      }

      if (mesa.estaLivre()) tx.update(_mesas.doc(mesa.id), {'status': StatusMesa.ocupada.valor});
    });

    return existente != null;
  }

  Stream<List<PedidoProduto>> listarItens(String pedidoId) {
    return _itens.where('pedidoId', isEqualTo: pedidoId).snapshots().map(_paraItens);
  }

  // UC02 / RNF002: o painel escuta o Firestore e se atualiza sozinho.
  Stream<List<ComandaCozinha>> filaCozinha() {
    return _itens.where('status', whereIn: [StatusItem.aberto.valor, StatusItem.pronto.valor]).snapshots().map((snap) {
      final grupos = <String, List<PedidoProduto>>{};
      for (final item in _paraItens(snap)) {
        grupos.putIfAbsent(item.pedidoId, () => []).add(item);
      }
      final fila = grupos.entries.map((e) => ComandaCozinha(e.key, e.value)).toList();
      final agora = DateTime.now();
      fila.sort((a, b) => (a.chegada ?? agora).compareTo(b.chegada ?? agora));
      return fila;
    });
  }

  // RN-06
  Future<void> marcarPronto(PedidoProduto item) async {
    if (item.status != StatusItem.aberto) return;
    item.marcarPronto();
    await _itens.doc(item.id).update({'status': item.status.valor});
  }

  Future<void> desfazerPronto(PedidoProduto item) async {
    if (item.status != StatusItem.pronto) return;
    await _itens.doc(item.id).update({'status': StatusItem.aberto.valor});
  }

  Future<void> entregarComanda(ComandaCozinha comanda) async {
    if (!comanda.podeEntregar) {
      throw RegraNegocioException('Ainda há itens em preparo nesta comanda.');
    }
    final batch = _db.batch();
    for (final item in comanda.itens) {
      item.marcarEntregue();
      batch.update(_itens.doc(item.id), {'status': item.status.valor});
    }
    await batch.commit();
  }

  Stream<List<Pedido>> listarAbertos(String mesaId) {
    return _pedidos
        .where('mesaId', isEqualTo: mesaId)
        .where('status', isEqualTo: StatusPedido.aberto.valor)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Pedido.fromMap(d.data(), docId: d.id)).toList());
  }

  Stream<Map<String, int>> contarAbertosPorMesa() {
    return _pedidos.where('status', isEqualTo: StatusPedido.aberto.valor).snapshots().map((snap) {
      final contagem = <String, int>{};
      for (final d in snap.docs) {
        final mesaId = d.data()['mesaId'] as String? ?? '';
        contagem[mesaId] = (contagem[mesaId] ?? 0) + 1;
      }
      return contagem;
    });
  }

  // UC03: comandas abertas da mesa agrupadas por cliente, com os itens de cada uma.
  Stream<List<ComandaCliente>> comandasDaMesa(String mesaId) {
    return listarAbertos(mesaId).switchMap((pedidos) {
      if (pedidos.isEmpty) return Stream.value(<ComandaCliente>[]);
      final ids = pedidos.map((p) => p.id!).toList();
      return _itens.where('pedidoId', whereIn: ids.take(30).toList()).snapshots().map((snap) {
        final itens = _paraItens(snap);
        final porCliente = <String, List<Pedido>>{};
        for (final p in pedidos) {
          porCliente.putIfAbsent(p.clienteChave, () => []).add(p);
        }
        final resultado = porCliente.values.map((grupo) {
          final idsGrupo = grupo.map((p) => p.id).toSet();
          final doGrupo = itens.where((i) => idsGrupo.contains(i.pedidoId)).toList()
            ..sort((a, b) => (a.dataPedido ?? DateTime.now()).compareTo(b.dataPedido ?? DateTime.now()));
          return ComandaCliente(grupo.first.cliente, grupo, doGrupo);
        }).toList()..sort((a, b) => a.cliente.toLowerCase().compareTo(b.cliente.toLowerCase()));
        return resultado;
      });
    });
  }

  // UC03 / RN-08 / RN-09. Retorna true quando a mesa ficou livre.
  Future<bool> fecharComanda(Mesa mesa, ComandaCliente comanda) async {
    final batch = _db.batch();
    for (final pedido in comanda.pedidos) {
      pedido.fechar();
      batch.update(_pedidos.doc(pedido.id), {
        'status': pedido.status.valor,
        'dataFechamento': FieldValue.serverTimestamp(),
        'valorPago': comanda.total,
      });
    }
    await batch.commit();

    final restantes = await _pedidos
        .where('mesaId', isEqualTo: mesa.id)
        .where('status', isEqualTo: StatusPedido.aberto.valor)
        .limit(1)
        .get();
    if (restantes.docs.isEmpty) {
      await _mesas.doc(mesa.id).update({'status': StatusMesa.livre.valor});
      return true;
    }
    return false;
  }

  // UC03, fluxo alternativo [4]: a diferença de quantidade volta (ou sai) do estoque.
  Future<void> alterarQuantidade(PedidoProduto item, int novaQtde) async {
    if (novaQtde < 1) throw RegraNegocioException('A quantidade deve ser pelo menos 1.');
    final diferenca = novaQtde - item.quantidade;
    if (diferenca == 0) return;
    await _db.runTransaction((tx) async {
      final prodRef = _produtos.doc(item.produtoId);
      final doc = await tx.get(prodRef);
      if (doc.exists) {
        final produto = Produto.fromMap(doc.data()!, docId: doc.id);
        if (diferenca > 0 && produto.qtdeEstoque < diferenca) {
          throw RegraNegocioException('⚠️ ${produto.nome} tem apenas ${produto.qtdeEstoque} unidade(s) em estoque');
        }
        final novoEstoque = produto.qtdeEstoque - diferenca;
        tx.update(prodRef, {
          'qtdeEstoque': novoEstoque,
          if (novoEstoque == 0) 'disponivel': false,
          if (produto.qtdeEstoque == 0 && novoEstoque > 0) 'disponivel': true,
        });
      }
      item.quantidade = novaQtde;
      tx.update(_itens.doc(item.id), {'quantidade': novaQtde, 'valorTotal': item.calcularValor()});
    });
  }

  Future<void> excluirItem(PedidoProduto item) async {
    await _db.runTransaction((tx) async {
      final prodRef = _produtos.doc(item.produtoId);
      final doc = await tx.get(prodRef);
      if (doc.exists) {
        final estoque = (doc.data()!['qtdeEstoque'] as num? ?? 0).toInt();
        tx.update(prodRef, {'qtdeEstoque': estoque + item.quantidade, if (estoque == 0) 'disponivel': true});
      }
      tx.delete(_itens.doc(item.id));
    });
  }

  List<PedidoProduto> _paraItens(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => PedidoProduto.fromMap(d.data(), docId: d.id)).toList();
}
