import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/formato.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/mesas/models/mesa.dart';
import 'package:comanda_vovo_rosa/pedidos/models/pedido_produto.dart';
import 'package:comanda_vovo_rosa/pedidos/pages/nova_comanda_page.dart';
import 'package:comanda_vovo_rosa/pedidos/services/pedido_service.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';

class MesaPage extends StatefulWidget {
  const MesaPage({super.key, required this.mesa, required this.usuario});
  final Mesa mesa;
  final Usuario usuario;

  @override
  State<MesaPage> createState() => _MesaPageState();
}

class _MesaPageState extends State<MesaPage> {
  final _service = PedidoService();
  late final _comandas = _service.comandasDaMesa(widget.mesa.id!);

  Color _corStatus(StatusItem s) => switch (s) {
    StatusItem.aberto => corAlerta,
    StatusItem.pronto => corPronto,
    StatusItem.entregue => Colors.blueGrey,
  };

  Future<void> _fechar(ComandaCliente comanda) async {
    final ok = await confirmar(
      context,
      'Pagar e Fechar Comanda',
      'Confirmar o pagamento de ${formatarMoeda(comanda.total)} de ${comanda.cliente}?',
      botao: 'Confirmar pagamento',
    );
    if (!ok) return;
    try {
      final mesaLivre = await _service.fecharComanda(widget.mesa, comanda);
      if (!mounted) return;
      mostrarSucesso(
        context,
        mesaLivre
            ? 'Pagamento registrado. A mesa ${widget.mesa.numero} está livre.'
            : 'Pagamento de ${comanda.cliente} registrado.',
      );
      if (mesaLivre) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) mostrarErro(context, 'Não foi possível fechar a comanda: $e');
    }
  }

  Future<void> _editarItem(PedidoProduto item) async {
    var qtde = item.quantidade;
    final acao = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(item.produtoNome),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: qtde > 1 ? () => setDialog(() => qtde--) : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('$qtde', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ),
              IconButton.filledTonal(onPressed: () => setDialog(() => qtde++), icon: const Icon(Icons.add)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'excluir'),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Excluir item'),
            ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, 'salvar'), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    try {
      if (acao == 'salvar') {
        await _service.alterarQuantidade(item, qtde);
        if (mounted) mostrarSucesso(context, 'Quantidade atualizada e total recalculado.');
      } else if (acao == 'excluir') {
        if (!mounted) return;
        if (await confirmar(
          context,
          'Excluir item',
          'Remover ${item.produtoNome} da comanda? O estoque será devolvido.',
          botao: 'Excluir',
        )) {
          await _service.excluirItem(item);
          if (mounted) mostrarSucesso(context, 'Item removido.');
        }
      }
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Erro ao alterar o item: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.usuario.isAdmin;
    return Scaffold(
      appBar: AppBar(title: Text('Mesa ${widget.mesa.numero}')),
      body: StreamBuilder<List<ComandaCliente>>(
        stream: _comandas,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Vazio('Erro: ${snapshot.error}');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final comandas = snapshot.data!;
          if (comandas.isEmpty) {
            return const Vazio('Não há comandas abertas para esta mesa.', icone: Icons.receipt_long);
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 96),
                itemCount: comandas.length,
                itemBuilder: (context, i) => _cartaoCliente(comandas[i], admin),
              ),
            ),
          );
        },
      ),
      floatingActionButton: widget.mesa.aceitaPedido
          ? FloatingActionButton.extended(
              heroTag: 'novaComandaMesa',
              icon: const Icon(Icons.add),
              label: const Text('Nova Comanda'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => NovaComandaPage(usuario: widget.usuario, mesaInicial: widget.mesa),
                ),
              ),
            )
          : null,
    );
  }

  Widget _cartaoCliente(ComandaCliente comanda, bool admin) {
    final pedido = comanda.pedidos.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.person, color: corCafe),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(comanda.cliente, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Text(
                  '${pedido.qtdePessoas} pessoa(s) · ${formatarHora(pedido.dataAbertura)}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            Text('Garçom: ${pedido.garcomNome}', style: const TextStyle(color: Colors.grey)),
            const Divider(),
            if (comanda.itens.isEmpty) const Text('Sem itens.'),
            for (final item in comanda.itens)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text('${item.quantidade}x ${item.produtoNome}', style: const TextStyle(fontSize: 16)),
                subtitle: Text(
                  '${formatarMoeda(item.precoUnitario)} un.'
                  '${item.observacao.isNotEmpty ? ' · Obs.: ${item.observacao}' : ''}',
                ),
                leading: Chip(
                  label: Text(item.status.rotulo, style: const TextStyle(color: Colors.white, fontSize: 12)),
                  backgroundColor: _corStatus(item.status),
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
                trailing: Text(formatarMoeda(item.valorTotal), style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: admin ? () => _editarItem(item) : null,
              ),
            const Divider(),
            Row(
              children: [
                const Text('Total', style: TextStyle(fontSize: 18)),
                const Spacer(),
                Text(formatarMoeda(comanda.total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Adicionar itens'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NovaComandaPage(
                        usuario: widget.usuario,
                        mesaInicial: widget.mesa,
                        clienteInicial: comanda.cliente,
                      ),
                    ),
                  ),
                ),
                if (admin)
                  FilledButton.icon(
                    icon: const Icon(Icons.payments),
                    label: const Text('Pagar e Fechar Comanda'),
                    onPressed: () => _fechar(comanda),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
