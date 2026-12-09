import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/categorias/models/categoria.dart';
import 'package:comanda_vovo_rosa/categorias/services/categoria_service.dart';
import 'package:comanda_vovo_rosa/commons/formato.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/mesas/models/mesa.dart';
import 'package:comanda_vovo_rosa/mesas/services/mesa_service.dart';
import 'package:comanda_vovo_rosa/pedidos/services/pedido_service.dart';
import 'package:comanda_vovo_rosa/produtos/models/produto.dart';
import 'package:comanda_vovo_rosa/produtos/services/produto_service.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';

class NovaComandaPage extends StatefulWidget {
  const NovaComandaPage({super.key, required this.usuario, this.mesaInicial, this.clienteInicial});
  final Usuario usuario;
  final Mesa? mesaInicial;
  final String? clienteInicial;

  @override
  State<NovaComandaPage> createState() => _NovaComandaPageState();
}

class _NovaComandaPageState extends State<NovaComandaPage> {
  final _mesasStream = MesaService().listarTodas();
  final _produtosStream = ProdutoService().listarDisponiveis();
  final _categoriasStream = CategoriaService().listarTodas();
  final _cliente = TextEditingController();
  final _carrinho = <ItemCarrinho>[];
  String? _mesaId;
  int _pessoas = 1;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _mesaId = widget.mesaInicial?.id;
    _cliente.text = widget.clienteInicial ?? '';
  }

  double get _total => _carrinho.fold(0, (s, i) => s + i.produto.preco * i.quantidade);

  int _qtdeNoCarrinho(Produto p) => _carrinho.where((i) => i.produto.id == p.id).fold(0, (s, i) => s + i.quantidade);

  void _adicionar(Produto produto) {
    if (!produto.temEstoque(_qtdeNoCarrinho(produto) + 1)) {
      mostrarErro(context, '⚠️ ${produto.nome} tem apenas ${produto.qtdeEstoque} unidade(s) em estoque');
      return;
    }
    setState(() {
      final existente = _carrinho.where((i) => i.produto.id == produto.id && i.observacao.isEmpty);
      if (existente.isNotEmpty) {
        existente.first.quantidade++;
      } else {
        _carrinho.add(ItemCarrinho(produto));
      }
    });
  }

  void _alterarQtde(ItemCarrinho item, int delta) {
    if (delta > 0 && !item.produto.temEstoque(_qtdeNoCarrinho(item.produto) + delta)) {
      mostrarErro(context, '⚠️ ${item.produto.nome} tem apenas ${item.produto.qtdeEstoque} unidade(s) em estoque');
      return;
    }
    setState(() {
      item.quantidade += delta;
      if (item.quantidade <= 0) _carrinho.remove(item);
    });
  }

  Future<void> _editarObservacao(ItemCarrinho item) async {
    final controle = TextEditingController(text: item.observacao);
    final texto = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Observação · ${item.produto.nome}'),
        content: MyTextField(controller: controle, labelText: 'Ex.: café sem açúcar', autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controle.text), child: const Text('Salvar')),
        ],
      ),
    );
    if (texto != null) setState(() => item.observacao = texto.trim());
  }

  Future<void> _confirmar(List<Mesa> mesas) async {
    final mesa = mesas.where((m) => m.id == _mesaId).firstOrNull;
    setState(() => _enviando = true);
    try {
      final adicionou = await PedidoService().abrirComanda(
        mesa: mesa,
        cliente: _cliente.text,
        qtdePessoas: _pessoas,
        garcom: widget.usuario,
        carrinho: _carrinho,
      );
      if (!mounted) return;
      mostrarSucesso(
        context,
        adicionou
            ? 'Itens adicionados à comanda de ${_cliente.text.trim()} e enviados à cozinha.'
            : 'Comanda aberta e pedido enviado à cozinha!',
      );
      Navigator.of(context).pop();
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, _mensagemErro(e));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  String _mensagemErro(Object e) {
    final texto = e.toString();
    final i = texto.indexOf('⚠️');
    return i >= 0 ? texto.substring(i) : 'Não foi possível registrar o pedido: $texto';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.clienteInicial != null ? 'Adicionar itens' : 'Nova Comanda')),
      body: StreamBuilder<List<Mesa>>(
        stream: _mesasStream,
        builder: (context, mesasSnap) {
          final mesas = (mesasSnap.data ?? []).where((m) => m.aceitaPedido).toList();
          return StreamBuilder<List<Categoria>>(
            stream: _categoriasStream,
            builder: (context, catSnap) {
              final categorias = catSnap.data ?? [];
              return StreamBuilder<List<Produto>>(
                stream: _produtosStream,
                builder: (context, prodSnap) {
                  if (!mesasSnap.hasData || !prodSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final largo = MediaQuery.sizeOf(context).width >= 840;
                  final dados = _dadosComanda(mesas);
                  final cardapio = _cardapio(prodSnap.data!, categorias);
                  final pedido = _resumoPedido(mesas);
                  if (largo) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ListView(padding: const EdgeInsets.all(12), children: [dados, ...cardapio]),
                        ),
                        const VerticalDivider(width: 1),
                        SizedBox(
                          width: 380,
                          child: ListView(padding: const EdgeInsets.all(12), children: [pedido]),
                        ),
                      ],
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    children: [dados, pedido, ...cardapio],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _dadosComanda(List<Mesa> mesas) {
    if (_mesaId != null && !mesas.any((m) => m.id == _mesaId)) _mesaId = null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _mesaId,
              decoration: const InputDecoration(labelText: 'Mesa', border: OutlineInputBorder()),
              items: mesas
                  .map((m) => DropdownMenuItem(value: m.id, child: Text('Mesa ${m.numero} · ${m.status.rotulo}')))
                  .toList(),
              onChanged: widget.mesaInicial != null ? null : (v) => setState(() => _mesaId = v),
            ),
            const SizedBox(height: 12),
            MyTextField(controller: _cliente, labelText: 'Nome do cliente', enabled: widget.clienteInicial == null),
            if (widget.clienteInicial == null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Pessoas na mesa', style: TextStyle(fontSize: 16)),
                  const Spacer(),
                  IconButton.filledTonal(
                    onPressed: _pessoas > 1 ? () => setState(() => _pessoas--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('$_pessoas', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  IconButton.filledTonal(onPressed: () => setState(() => _pessoas++), icon: const Icon(Icons.add)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _cardapio(List<Produto> produtos, List<Categoria> categorias) {
    if (produtos.isEmpty) return [const Vazio('Nenhum produto disponível no momento.', icone: Icons.no_food)];
    final nomes = {for (final c in categorias) c.id: c.descricao};
    final grupos = <String, List<Produto>>{};
    for (final p in produtos) {
      grupos.putIfAbsent(nomes[p.categoriaId] ?? 'Outros', () => []).add(p);
    }
    final chaves = grupos.keys.toList()..sort();
    return [
      for (final categoria in chaves) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
          child: Text(
            categoria,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: corCafe),
          ),
        ),
        for (final p in grupos[categoria]!)
          Card(
            child: ListTile(
              title: Text(p.nome, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${formatarMoeda(p.preco)} · ${p.qtdeEstoque} em estoque',
                style: TextStyle(color: p.estoqueBaixo ? corAlerta : null),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_qtdeNoCarrinho(p) > 0) Badge(label: Text('${_qtdeNoCarrinho(p)}'), backgroundColor: corRosa),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: () => _adicionar(p), icon: const Icon(Icons.add, color: Colors.white), tooltip: 'Adicionar'),
                ],
              ),
              onTap: () => _adicionar(p),
            ),
          ),
      ],
    ];
  }

  Widget _resumoPedido(List<Mesa> mesas) {
    return Card(
      color: const Color(0xFFFFF3F5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Itens do pedido', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (_carrinho.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Toque nos produtos do cardápio para adicionar.'),
              ),
            for (final item in _carrinho)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${item.produto.nome} · ${formatarMoeda(item.produto.preco * item.quantidade)}'),
                subtitle: InkWell(
                  onTap: () => _editarObservacao(item),
                  child: Text(
                    item.observacao.isEmpty ? '+ observação' : 'Obs.: ${item.observacao}',
                    style: TextStyle(color: item.observacao.isEmpty ? Colors.grey : corCafe),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(onPressed: () => _alterarQtde(item, -1), icon: const Icon(Icons.remove_circle_outline)),
                    Text('${item.quantidade}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(onPressed: () => _alterarQtde(item, 1), icon: const Icon(Icons.add_circle_outline)),
                  ],
                ),
              ),
            const Divider(),
            Row(
              children: [
                const Text('Total', style: TextStyle(fontSize: 18)),
                const Spacer(),
                Text(formatarMoeda(_total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _enviando ? null : () => _confirmar(mesas),
              icon: _enviando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: const Text('Confirmar Pedido'),
            ),
          ],
        ),
      ),
    );
  }
}
