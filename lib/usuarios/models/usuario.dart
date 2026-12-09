import 'package:comanda_vovo_rosa/commons/enums.dart';

class Usuario {
  String? id;
  String nome;
  String email;
  TipoUsuario tipo;
  bool ativo;

  Usuario({this.id, required this.nome, required this.email, this.tipo = TipoUsuario.garcom, this.ativo = true});

  bool temPermissao(TipoUsuario exigido) => ativo && (tipo == TipoUsuario.admin || tipo == exigido);

  bool get isAdmin => tipo == TipoUsuario.admin;

  Map<String, dynamic> toMap() => {'nome': nome, 'email': email, 'tipo': tipo.valor, 'ativo': ativo};

  factory Usuario.fromMap(Map<String, dynamic> map, {String? docId}) => Usuario(
    id: docId,
    nome: map['nome'] as String? ?? '',
    email: map['email'] as String? ?? '',
    tipo: TipoUsuario.deValor(map['tipo'] as String?),
    ativo: map['ativo'] as bool? ?? true,
  );
}
