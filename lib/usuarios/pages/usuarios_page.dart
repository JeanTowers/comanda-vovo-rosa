import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';
import 'package:comanda_vovo_rosa/usuarios/services/usuario_service.dart';

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({super.key});

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  final _service = UsuarioService();
  late final _usuarios = _service.listarTodos();

  IconData _icone(TipoUsuario t) => switch (t) {
    TipoUsuario.garcom => Icons.room_service,
    TipoUsuario.cozinha => Icons.soup_kitchen,
    TipoUsuario.admin => Icons.admin_panel_settings,
  };

  Future<void> _formulario([Usuario? usuario]) async {
    final nome = TextEditingController(text: usuario?.nome ?? '');
    final email = TextEditingController(text: usuario?.email ?? '');
    final senha = TextEditingController();
    var tipo = usuario?.tipo ?? TipoUsuario.garcom;
    var ativo = usuario?.ativo ?? true;
    final novo = usuario == null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(novo ? 'Novo usuário' : 'Editar usuário'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MyTextField(controller: nome, labelText: 'Nome'),
                  const SizedBox(height: 12),
                  MyTextField(
                    controller: email,
                    labelText: 'E-mail',
                    enabled: novo,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (novo) ...[
                    const SizedBox(height: 12),
                    MyTextField(controller: senha, labelText: 'Senha inicial (mín. 6)', obscureText: true),
                  ],
                  const SizedBox(height: 16),
                  SegmentedButton<TipoUsuario>(
                    segments: TipoUsuario.values
                        .map((t) => ButtonSegment(value: t, label: Text(t == TipoUsuario.admin ? 'Admin' : t.rotulo), icon: Icon(_icone(t))))
                        .toList(),
                    selected: {tipo},
                    onSelectionChanged: (s) => setDialog(() => tipo = s.first),
                  ),
                  if (!novo)
                    SwitchListTile(
                      title: const Text('Ativo'),
                      value: ativo,
                      onChanged: (v) => setDialog(() => ativo = v),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      if (novo) {
        await _service.criar(Usuario(nome: nome.text, email: email.text, tipo: tipo), senha.text);
      } else {
        await _service.atualizar(
          Usuario(id: usuario.id, nome: nome.text, email: usuario.email, tipo: tipo, ativo: ativo),
        );
      }
      if (mounted) mostrarSucesso(context, 'Usuário salvo.');
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Erro ao salvar usuário: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Usuários')),
      body: StreamBuilder<List<Usuario>>(
        stream: _usuarios,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Vazio('Erro: ${snapshot.error}');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              for (final u in snapshot.data!)
                Card(
                  child: ListTile(
                    leading: Icon(_icone(u.tipo), color: u.ativo ? null : Colors.grey),
                    title: Text(u.nome, style: TextStyle(color: u.ativo ? null : Colors.grey)),
                    subtitle: Text('${u.email} · ${u.tipo.rotulo}${u.ativo ? '' : ' · Desativado'}'),
                    onTap: () => _formulario(u),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _formulario(), child: const Icon(Icons.person_add)),
    );
  }
}
