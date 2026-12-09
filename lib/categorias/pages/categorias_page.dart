import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/categorias/models/categoria.dart';
import 'package:comanda_vovo_rosa/categorias/services/categoria_service.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';

class CategoriasPage extends StatefulWidget {
  const CategoriasPage({super.key});

  @override
  State<CategoriasPage> createState() => _CategoriasPageState();
}

class _CategoriasPageState extends State<CategoriasPage> {
  final _service = CategoriaService();
  late final _categorias = _service.listarTodas();

  Future<void> _formulario([Categoria? categoria]) async {
    final controle = TextEditingController(text: categoria?.descricao ?? '');
    final texto = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(categoria == null ? 'Nova categoria' : 'Editar categoria'),
        content: MyTextField(controller: controle, labelText: 'Descrição', autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controle.text), child: const Text('Salvar')),
        ],
      ),
    );
    if (texto == null) return;
    await _executar(() => _service.salvar(Categoria(id: categoria?.id, descricao: texto)), 'Categoria salva.');
  }

  Future<void> _excluir(Categoria categoria) async {
    if (!await confirmar(context, 'Excluir categoria', 'Excluir "${categoria.descricao}"?', botao: 'Excluir')) return;
    await _executar(() => _service.excluir(categoria), 'Categoria excluída.');
  }

  Future<void> _executar(Future<void> Function() acao, String sucesso) async {
    try {
      await acao();
      if (mounted) mostrarSucesso(context, sucesso);
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Erro: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: StreamBuilder<List<Categoria>>(
        stream: _categorias,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Vazio('Erro: ${snapshot.error}');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final lista = snapshot.data!;
          if (lista.isEmpty) return const Vazio('Nenhuma categoria cadastrada.', icone: Icons.category);
          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              for (final c in lista)
                Card(
                  child: ListTile(
                    title: Text(c.descricao, style: const TextStyle(fontSize: 17)),
                    onTap: () => _formulario(c),
                    trailing: IconButton(
                      tooltip: 'Excluir',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _excluir(c),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _formulario(), child: const Icon(Icons.add)),
    );
  }
}
