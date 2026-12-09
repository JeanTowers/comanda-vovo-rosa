import 'package:flutter/material.dart';

void mostrarSucesso(BuildContext context, String texto) => _mostrar(context, texto, Colors.green.shade700);

void mostrarErro(BuildContext context, String texto) => _mostrar(context, texto, Colors.red.shade700);

void _mostrar(BuildContext context, String texto, Color cor) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto), backgroundColor: cor, duration: const Duration(seconds: 3)));
}

Future<bool> confirmar(BuildContext context, String titulo, String texto, {String botao = 'Confirmar'}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(texto),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(botao)),
      ],
    ),
  );
  return ok ?? false;
}

class RegraNegocioException implements Exception {
  RegraNegocioException(this.mensagem);
  final String mensagem;

  @override
  String toString() => mensagem;
}

class Vazio extends StatelessWidget {
  const Vazio(this.texto, {super.key, this.icone = Icons.inbox_outlined});
  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
