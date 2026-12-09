import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comanda_vovo_rosa/commons/enums.dart';

class PedidoProduto {
  String? id;
  String pedidoId;
  String produtoId;
  String produtoNome;
  double precoUnitario;
  int quantidade;
  double valorTotal;
  String observacao;
  StatusItem status;
  DateTime? dataPedido;
  int mesaNumero;
  String cliente;

  PedidoProduto({
    this.id,
    required this.pedidoId,
    required this.produtoId,
    required this.produtoNome,
    required this.precoUnitario,
    required this.quantidade,
    this.observacao = '',
    this.status = StatusItem.aberto,
    this.dataPedido,
    this.mesaNumero = 0,
    this.cliente = '',
  }) : valorTotal = precoUnitario * quantidade;

  // RN-05: valor do item = quantidade x preço unitário.
  double calcularValor() => valorTotal = precoUnitario * quantidade;

  void marcarPronto() => status = StatusItem.pronto;

  void marcarEntregue() => status = StatusItem.entregue;

  Map<String, dynamic> toMap() => {
    'pedidoId': pedidoId,
    'produtoId': produtoId,
    'produtoNome': produtoNome,
    'precoUnitario': precoUnitario,
    'quantidade': quantidade,
    'valorTotal': calcularValor(),
    'observacao': observacao.trim(),
    'status': status.valor,
    'dataPedido': dataPedido != null ? Timestamp.fromDate(dataPedido!) : FieldValue.serverTimestamp(),
    'mesaNumero': mesaNumero,
    'cliente': cliente,
  };

  factory PedidoProduto.fromMap(Map<String, dynamic> map, {String? docId}) => PedidoProduto(
    id: docId,
    pedidoId: map['pedidoId'] as String? ?? '',
    produtoId: map['produtoId'] as String? ?? '',
    produtoNome: map['produtoNome'] as String? ?? '',
    precoUnitario: (map['precoUnitario'] as num?)?.toDouble() ?? 0,
    quantidade: (map['quantidade'] as num?)?.toInt() ?? 0,
    observacao: map['observacao'] as String? ?? '',
    status: StatusItem.deValor(map['status'] as String?),
    dataPedido: (map['dataPedido'] as Timestamp?)?.toDate(),
    mesaNumero: (map['mesaNumero'] as num?)?.toInt() ?? 0,
    cliente: map['cliente'] as String? ?? '',
  );
}
