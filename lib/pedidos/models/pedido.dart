import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/pedidos/models/pedido_produto.dart';

class Pedido {
  String? id;
  String mesaId;
  int mesaNumero;
  String usuarioId;
  String garcomNome;
  String cliente;
  DateTime? dataAbertura;
  int qtdePessoas;
  StatusPedido status;

  Pedido({
    this.id,
    required this.mesaId,
    required this.mesaNumero,
    required this.usuarioId,
    required this.garcomNome,
    required this.cliente,
    this.dataAbertura,
    this.qtdePessoas = 1,
    this.status = StatusPedido.aberto,
  });

  static String chaveCliente(String nome) => nome.trim().toLowerCase();

  String get clienteChave => chaveCliente(cliente);

  static double calcularTotal(Iterable<PedidoProduto> itens) => itens.fold(0.0, (soma, item) => soma + item.valorTotal);

  void fechar() => status = StatusPedido.fechado;

  Map<String, dynamic> toMap() => {
    'mesaId': mesaId,
    'mesaNumero': mesaNumero,
    'usuarioId': usuarioId,
    'garcomNome': garcomNome,
    'cliente': cliente.trim(),
    'clienteChave': clienteChave,
    'dataAbertura': dataAbertura != null ? Timestamp.fromDate(dataAbertura!) : FieldValue.serverTimestamp(),
    'qtdePessoas': qtdePessoas,
    'status': status.valor,
  };

  factory Pedido.fromMap(Map<String, dynamic> map, {String? docId}) => Pedido(
    id: docId,
    mesaId: map['mesaId'] as String? ?? '',
    mesaNumero: (map['mesaNumero'] as num?)?.toInt() ?? 0,
    usuarioId: map['usuarioId'] as String? ?? '',
    garcomNome: map['garcomNome'] as String? ?? '',
    cliente: map['cliente'] as String? ?? '',
    dataAbertura: (map['dataAbertura'] as Timestamp?)?.toDate(),
    qtdePessoas: (map['qtdePessoas'] as num?)?.toInt() ?? 1,
    status: StatusPedido.deValor(map['status'] as String?),
  );
}
