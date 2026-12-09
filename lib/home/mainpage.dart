import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/cozinha/pages/painel_cozinha_page.dart';
import 'package:comanda_vovo_rosa/home/cadastros_page.dart';
import 'package:comanda_vovo_rosa/mesas/pages/mesas_page.dart';
import 'package:comanda_vovo_rosa/produtos/pages/estoque_page.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';
import 'package:comanda_vovo_rosa/usuarios/services/usuario_service.dart';

class _Aba {
  const _Aba(this.titulo, this.icone, this.pagina);
  final String titulo;
  final IconData icone;
  final Widget pagina;
}

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.usuario});
  final Usuario usuario;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;

  // RF001: cada tipo de usuário só vê as telas que pode usar.
  List<_Aba> _abas() {
    final u = widget.usuario;
    final mesas = _Aba('Mesas', Icons.table_restaurant, MesasPage(usuario: u));
    final cozinha = _Aba('Cozinha', Icons.soup_kitchen, const PainelCozinhaPage());
    final estoque = _Aba('Estoque', Icons.inventory_2, const EstoquePage());
    final cadastros = _Aba('Cadastros', Icons.settings, const CadastrosPage());
    switch (u.tipo) {
      case TipoUsuario.garcom:
        return [mesas];
      case TipoUsuario.cozinha:
        return [cozinha, estoque];
      case TipoUsuario.admin:
        return [mesas, cozinha, estoque, cadastros];
    }
  }

  Future<void> _sair() async {
    if (await confirmar(context, 'Sair', 'Deseja sair do aplicativo?', botao: 'Sair')) {
      await UsuarioService().sair();
    }
  }

  @override
  Widget build(BuildContext context) {
    final abas = _abas();
    if (index >= abas.length) index = 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(abas[index].titulo),
        leading: const Icon(Icons.coffee),
        actions: [
          Center(
            child: Text(
              '${widget.usuario.nome.split(' ').first} · ${widget.usuario.tipo.rotulo}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          IconButton(tooltip: 'Sair', icon: const Icon(Icons.logout), onPressed: _sair),
        ],
      ),
      body: IndexedStack(index: index, children: abas.map((a) => a.pagina).toList()),
      bottomNavigationBar: abas.length < 2
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (value) => setState(() => index = value),
              destinations: abas.map((a) => NavigationDestination(icon: Icon(a.icone), label: a.titulo)).toList(),
            ),
    );
  }
}
