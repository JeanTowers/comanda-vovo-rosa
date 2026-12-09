import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/home/mainpage.dart';
import 'package:comanda_vovo_rosa/login/pages/login_page.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';
import 'package:comanda_vovo_rosa/usuarios/services/usuario_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _stream = UsuarioService().usuarioLogado();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Usuario?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final usuario = snapshot.data;
        if (usuario == null || !usuario.ativo) return const LoginPage();
        return MainPage(usuario: usuario);
      },
    );
  }
}
