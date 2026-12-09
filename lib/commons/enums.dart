enum TipoUsuario {
  garcom('Garçom'),
  cozinha('Cozinha'),
  admin('Administrador');

  const TipoUsuario(this.rotulo);
  final String rotulo;

  String get valor => name.toUpperCase();

  static TipoUsuario deValor(String? v) =>
      TipoUsuario.values.firstWhere((t) => t.valor == v, orElse: () => TipoUsuario.garcom);
}

enum StatusMesa {
  livre('Livre'),
  ocupada('Ocupada'),
  inativa('Inativa');

  const StatusMesa(this.rotulo);
  final String rotulo;

  String get valor => name.toUpperCase();

  static StatusMesa deValor(String? v) =>
      StatusMesa.values.firstWhere((s) => s.valor == v, orElse: () => StatusMesa.livre);
}

enum StatusPedido {
  aberto('Aberto'),
  fechado('Fechado');

  const StatusPedido(this.rotulo);
  final String rotulo;

  String get valor => name.toUpperCase();

  static StatusPedido deValor(String? v) =>
      StatusPedido.values.firstWhere((s) => s.valor == v, orElse: () => StatusPedido.aberto);
}

enum StatusItem {
  aberto('Aberto'),
  pronto('Pronto'),
  entregue('Entregue');

  const StatusItem(this.rotulo);
  final String rotulo;

  String get valor => name.toUpperCase();

  static StatusItem deValor(String? v) =>
      StatusItem.values.firstWhere((s) => s.valor == v, orElse: () => StatusItem.aberto);
}
