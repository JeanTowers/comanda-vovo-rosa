import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/formato.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/pedidos/models/pedido_produto.dart';
import 'package:comanda_vovo_rosa/pedidos/services/pedido_service.dart';

class PainelCozinhaPage extends StatefulWidget {
  const PainelCozinhaPage({super.key});

  @override
  State<PainelCozinhaPage> createState() => _PainelCozinhaPageState();
}

class _PainelCozinhaPageState extends State<PainelCozinhaPage> {
  final _service = PedidoService();
  late final _fila = _service.filaCozinha();

  Future<void> _executar(Future<void> Function() acao, [String? sucesso]) async {
    try {
      await acao();
      if (sucesso != null && mounted) mostrarSucesso(context, sucesso);
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Erro: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ComandaCozinha>>(
      stream: _fila,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Vazio('Erro ao carregar o painel: ${snapshot.error}');
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final fila = snapshot.data!;
        if (fila.isEmpty) return const Vazio('✓ Tudo pronto!', icone: Icons.check_circle_outline);
        final colunas = (MediaQuery.sizeOf(context).width / 380).floor().clamp(1, 4);
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: colunas,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 360,
          ),
          itemCount: fila.length,
          itemBuilder: (context, i) => _cartao(fila[i], i + 1),
        );
      },
    );
  }

  Widget _cartao(ComandaCozinha comanda, int posicao) {
    final pronta = comanda.podeEntregar;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: pronta ? corPronto : corCafe, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: pronta ? corPronto : corCafe,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Row(
              children: [
                CircleAvatar(radius: 14, backgroundColor: Colors.white, child: Text('$posicao')),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mesa ${comanda.mesaNumero} · ${comanda.cliente}',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(formatarHora(comanda.chegada), style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
          Expanded(child: ListView(children: [for (final item in comanda.itens) _linhaItem(item)])),
          if (pronta)
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: corPronto),
                icon: const Icon(Icons.room_service),
                label: const Text('Entregar Comanda'),
                onPressed: () => _executar(
                  () => _service.entregarComanda(comanda),
                  'Comanda da mesa ${comanda.mesaNumero} entregue.',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _linhaItem(PedidoProduto item) {
    final pronto = item.status == StatusItem.pronto;
    return Container(
      color: pronto ? corPronto.withValues(alpha: 0.12) : null,
      child: ListTile(
        title: Text(
          '${item.quantidade}x ${item.produtoNome}',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: pronto ? corPronto : null,
            decoration: pronto ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: item.observacao.isNotEmpty
            ? Text(
                '⚠ ${item.observacao}',
                style: const TextStyle(color: corAlerta, fontWeight: FontWeight.w600),
              )
            : null,
        trailing: pronto
            ? IconButton(
                tooltip: 'Desfazer',
                icon: const Icon(Icons.check_circle, color: corPronto, size: 32),
                onPressed: () => _executar(() => _service.desfazerPronto(item)),
              )
            : FilledButton.tonal(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => _executar(() => _service.marcarPronto(item)),
                child: const Text('Marcar Pronto'),
              ),
      ),
    );
  }
}
