import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/commons/enums.dart';
import 'package:comanda_vovo_rosa/commons/formato.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/mesas/models/mesa.dart';
import 'package:comanda_vovo_rosa/mesas/services/mesa_service.dart';

class MesasCadastroPage extends StatefulWidget {
  const MesasCadastroPage({super.key});

  @override
  State<MesasCadastroPage> createState() => _MesasCadastroPageState();
}

class _MesasCadastroPageState extends State<MesasCadastroPage> {
  final _service = MesaService();
  late final _mesas = _service.listarTodas();

  Future<void> _formulario([Mesa? mesa]) async {
    final numero = TextEditingController(text: mesa != null ? '${mesa.numero}' : '');
    var status = mesa?.status ?? StatusMesa.livre;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(mesa == null ? 'Nova mesa' : 'Editar mesa ${mesa.numero}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyTextField(
                controller: numero,
                labelText: 'Número',
                keyboardType: TextInputType.number,
                inputFormatters: soNumeros,
                autofocus: true,
              ),
              const SizedBox(height: 16),
              SegmentedButton<StatusMesa>(
                segments: StatusMesa.values.map((s) => ButtonSegment(value: s, label: Text(s.rotulo))).toList(),
                selected: {status},
                onSelectionChanged: (s) => setDialog(() => status = s.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await _executar(
      () => _service.salvar(Mesa(id: mesa?.id, numero: int.tryParse(numero.text) ?? 0, status: status)),
      'Mesa salva.',
    );
  }

  Future<void> _excluir(Mesa mesa) async {
    if (!await confirmar(context, 'Excluir mesa', 'Excluir a mesa ${mesa.numero}?', botao: 'Excluir')) return;
    await _executar(() => _service.excluir(mesa), 'Mesa excluída.');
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
      appBar: AppBar(title: const Text('Mesas')),
      body: StreamBuilder<List<Mesa>>(
        stream: _mesas,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Vazio('Erro: ${snapshot.error}');
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final lista = snapshot.data!;
          if (lista.isEmpty) return const Vazio('Nenhuma mesa cadastrada.', icone: Icons.table_restaurant);
          return ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              for (final m in lista)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.table_restaurant),
                    title: Text('Mesa ${m.numero}', style: const TextStyle(fontSize: 17)),
                    subtitle: Text(m.status.rotulo),
                    onTap: () => _formulario(m),
                    trailing: IconButton(
                      tooltip: 'Excluir',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _excluir(m),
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
