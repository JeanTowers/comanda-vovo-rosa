import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/categorias/models/categoria.dart';
import 'package:comanda_vovo_rosa/categorias/services/categoria_service.dart';
import 'package:comanda_vovo_rosa/commons/formato.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/produtos/models/produto.dart';
import 'package:comanda_vovo_rosa/produtos/pages/produto_form_page.dart';
import 'package:comanda_vovo_rosa/produtos/services/produto_service.dart';

class EstoquePage extends StatefulWidget {
  const EstoquePage({super.key});

  @override
  State<EstoquePage> createState() => _EstoquePageState();
}

class _EstoquePageState extends State<EstoquePage> {
  final _service = ProdutoService();
  late final _produtos = _service.listarTodos();
  final _categorias = CategoriaService().listarTodas();

  Future<void> _atualizarEstoque(Produto produto) async {
    final controle = TextEditingController(text: '${produto.qtdeEstoque}');
    final valor = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Estoque · ${produto.nome}'),
        content: MyTextField(
          controller: controle,
          labelText: 'Nova quantidade',
          keyboardType: TextInputType.number,
          inputFormatters: soNumeros,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controle.text), child: const Text('Salvar')),
        ],
      ),
    );
    if (valor == null) return;
    final qtde = int.tryParse(valor);
    if (qtde == null) {
      if (mounted) mostrarErro(context, 'Informe uma quantidade válida.');
      return;
    }
    await _executar(() => _service.atualizarEstoque(produto, qtde), 'Estoque de ${produto.nome} atualizado.');
  }

  Future<void> _excluir(Produto produto) async {
    if (!await confirmar(context, 'Excluir produto', 'Excluir "${produto.nome}"?', botao: 'Excluir')) return;
    await _executar(() => _service.excluir(produto), 'Produto excluído.');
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
      body: StreamBuilder<List<Categoria>>(
        stream: _categorias,
        builder: (context, catSnap) {
          final nomes = {for (final c in catSnap.data ?? <Categoria>[]) c.id: c.descricao};
          return StreamBuilder<List<Produto>>(
            stream: _produtos,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Vazio('Erro: ${snapshot.error}');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final produtos = snapshot.data!;
              if (produtos.isEmpty) return const Vazio('Nenhum produto cadastrado.', icone: Icons.inventory_2);
              final baixos = produtos.where((p) => p.estoqueBaixo).length;
              return ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 96),
                children: [
                  if (baixos > 0)
                    Card(
                      color: corAlerta.withValues(alpha: 0.12),
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber, color: corAlerta),
                        title: Text('$baixos produto(s) com estoque baixo (até ${Produto.limiteEstoqueBaixo} un.)'),
                      ),
                    ),
                  for (final p in produtos) _linha(p, nomes[p.categoriaId]),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'novoProduto',
        icon: const Icon(Icons.add),
        label: const Text('Adicionar Produto'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProdutoFormPage())),
      ),
    );
  }

  Widget _linha(Produto p, String? categoria) {
    final cor = !p.disponivel ? Colors.grey : (p.estoqueBaixo ? corAlerta : corPronto);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cor.withValues(alpha: 0.15),
          child: Text(
            '${p.qtdeEstoque}',
            style: TextStyle(color: cor, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(p.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${formatarMoeda(p.preco)} · ${categoria ?? 'Sem categoria'}'
          '${p.disponivel ? '' : ' · Indisponível'}'
          '${p.estoqueBaixo && p.disponivel ? ' · Estoque baixo' : ''}',
          style: TextStyle(color: p.estoqueBaixo || !p.disponivel ? cor : null),
        ),
        onTap: () => _atualizarEstoque(p),
        trailing: PopupMenuButton<String>(
          onSelected: (acao) {
            switch (acao) {
              case 'estoque':
                _atualizarEstoque(p);
              case 'editar':
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProdutoFormPage(produto: p)));
              case 'disponivel':
                _executar(
                  () => _service.alternarDisponivel(p),
                  p.disponivel ? '${p.nome} marcado como indisponível.' : '${p.nome} liberado para venda.',
                );
              case 'excluir':
                _excluir(p);
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'estoque', child: Text('Atualizar estoque')),
            const PopupMenuItem(value: 'editar', child: Text('Editar')),
            PopupMenuItem(
              value: 'disponivel',
              child: Text(p.disponivel ? 'Marcar indisponível' : 'Liberar para venda'),
            ),
            const PopupMenuItem(value: 'excluir', child: Text('Excluir')),
          ],
        ),
      ),
    );
  }
}
