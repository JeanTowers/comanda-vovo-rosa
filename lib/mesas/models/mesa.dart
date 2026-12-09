import 'package:comanda_vovo_rosa/commons/enums.dart';

class Mesa {
  String? id;
  int numero;
  StatusMesa status;

  Mesa({this.id, required this.numero, this.status = StatusMesa.livre});

  bool estaLivre() => status == StatusMesa.livre;

  bool get aceitaPedido => status != StatusMesa.inativa;

  Map<String, dynamic> toMap() => {'numero': numero, 'status': status.valor};

  factory Mesa.fromMap(Map<String, dynamic> map, {String? docId}) => Mesa(
    id: docId,
    numero: (map['numero'] as num?)?.toInt() ?? 0,
    status: StatusMesa.deValor(map['status'] as String?),
  );
}
