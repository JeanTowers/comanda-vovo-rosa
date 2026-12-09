import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/usuarios/services/usuario_service.dart';

class PrimeiroAcessoPage extends StatefulWidget {
  const PrimeiroAcessoPage({super.key});

  @override
  State<PrimeiroAcessoPage> createState() => _PrimeiroAcessoPageState();
}

class _PrimeiroAcessoPageState extends State<PrimeiroAcessoPage> {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _service = UsuarioService();
  bool _salvando = false;

  Future<void> _criar() async {
    setState(() => _salvando = true);
    try {
      await _service.criarPrimeiroAdmin(_nome.text, _email.text, _senha.text);
      if (!mounted) return;
      mostrarSucesso(context, 'Administrador criado. Bem-vindo!');
      Navigator.of(context).pop();
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Erro ao criar administrador: $e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Primeiro acesso')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Use apenas na primeira vez: cria o administrador do café. '
                  'Depois disso, os outros usuários são cadastrados por ele.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                MyTextField(controller: _nome, labelText: 'Nome'),
                const SizedBox(height: 12),
                MyTextField(controller: _email, labelText: 'E-mail', keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                MyTextField(controller: _senha, labelText: 'Senha (mín. 6 caracteres)', obscureText: true),
                const SizedBox(height: 24),
                FilledButton(onPressed: _salvando ? null : _criar, child: const Text('Criar administrador')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
