import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/categorias/pages/categorias_page.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/home/dados_exemplo_service.dart';
import 'package:comanda_vovo_rosa/mesas/pages/mesas_cadastro_page.dart';
import 'package:comanda_vovo_rosa/usuarios/pages/usuarios_page.dart';

class CadastrosPage extends StatelessWidget {
  const CadastrosPage({super.key});

  Future<void> _popular(BuildContext context) async {
    if (!await confirmar(
      context,
      'Dados de exemplo',
      'Cadastrar categorias, produtos e mesas de exemplo? Só funciona com o cardápio vazio.',
      botao: 'Cadastrar',
    )) {
      return;
    }
    try {
      final resumo = await DadosExemploService().popular();
      if (context.mounted) mostrarSucesso(context, resumo);
    } on RegraNegocioException catch (e) {
      if (context.mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (context.mounted) mostrarErro(context, 'Erro: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    void abrir(Widget pagina) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => pagina));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.category, size: 32),
                title: const Text('Categorias'),
                subtitle: const Text('Bebidas quentes, salgados, doces...'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrir(const CategoriasPage()),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.table_restaurant, size: 32),
                title: const Text('Mesas'),
                subtitle: const Text('Cadastrar mesas e alterar status'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrir(const MesasCadastroPage()),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.people, size: 32),
                title: const Text('Usuários'),
                subtitle: const Text('Garçons, cozinha e administradores'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => abrir(const UsuariosPage()),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.auto_awesome, size: 32),
                title: const Text('Carregar dados de exemplo'),
                subtitle: const Text('Cardápio do café e 8 mesas, para testes e apresentação'),
                onTap: () => _popular(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
