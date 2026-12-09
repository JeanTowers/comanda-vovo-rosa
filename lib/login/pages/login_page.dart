import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/login/pages/primeiro_acesso_page.dart';
import 'package:comanda_vovo_rosa/usuarios/services/usuario_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _service = UsuarioService();
  bool _carregando = false;

  Future<void> _entrar() async {
    setState(() => _carregando = true);
    try {
      await _service.login(_email.text, _senha.text);
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Não foi possível entrar: $e');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.coffee, size: 80, color: corCafe),
                const SizedBox(height: 8),
                const Text(
                  'Café da Vovó Rosa',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: corCafe),
                ),
                const Text(
                  'Comanda Digital',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: corRosa),
                ),
                const SizedBox(height: 32),
                MyTextField(controller: _email, labelText: 'E-mail', keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                MyTextField(
                  controller: _senha,
                  labelText: 'Senha',
                  obscureText: true,
                  onSubmitted: (_) => _carregando ? null : _entrar(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _carregando ? null : _entrar,
                  child: _carregando
                      ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Entrar'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrimeiroAcessoPage())),
                  child: const Text('Primeiro acesso: criar administrador'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
