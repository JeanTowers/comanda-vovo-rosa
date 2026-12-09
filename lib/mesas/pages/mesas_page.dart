import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/tema.dart';
import 'package:comanda_vovo_rosa/mesas/models/mesa.dart';
import 'package:comanda_vovo_rosa/mesas/services/mesa_service.dart';
import 'package:comanda_vovo_rosa/pedidos/pages/mesa_page.dart';
import 'package:comanda_vovo_rosa/pedidos/pages/nova_comanda_page.dart';
import 'package:comanda_vovo_rosa/pedidos/services/pedido_service.dart';
import 'package:comanda_vovo_rosa/usuarios/models/usuario.dart';

class MesasPage extends StatefulWidget {
  const MesasPage({super.key, required this.usuario});
  final Usuario usuario;

  @override
  State<MesasPage> createState() => _MesasPageState();
}

class _MesasPageState extends State<MesasPage> {
  final _mesas = MesaService().listarTodas();
  final _contagem = PedidoService().contarAbertosPorMesa();

  Color _cor(StatusMesa status) => switch (status) {
    StatusMesa.livre => corPronto,
    StatusMesa.ocupada => corRosa,
    StatusMesa.inativa => Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<Map<String, int>>(
        stream: _contagem,
        builder: (context, contagemSnap) {
          final contagem = contagemSnap.data ?? {};
          return StreamBuilder<List<Mesa>>(
            stream: _mesas,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Vazio('Erro ao carregar mesas: ${snapshot.error}');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final mesas = snapshot.data!;
              if (mesas.isEmpty) {
                return const Vazio(
                  'Nenhuma mesa cadastrada.\nO administrador cadastra em Cadastros.',
                  icone: Icons.table_restaurant,
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: mesas.length,
                itemBuilder: (context, i) {
                  final mesa = mesas[i];
                  final abertas = contagem[mesa.id] ?? 0;
                  final cor = _cor(mesa.status);
                  return Material(
                    color: cor.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: cor, width: 2),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MesaPage(mesa: mesa, usuario: widget.usuario),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.table_restaurant, size: 36, color: cor),
                          Text(
                            'Mesa ${mesa.numero}',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            mesa.status.rotulo,
                            style: TextStyle(color: cor, fontWeight: FontWeight.w600),
                          ),
                          if (abertas > 0) Text('$abertas comanda(s)', style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'novaComanda',
        icon: const Icon(Icons.add),
        label: const Text('Nova Comanda'),
        onPressed: () =>
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => NovaComandaPage(usuario: widget.usuario))),
      ),
    );
  }
}
