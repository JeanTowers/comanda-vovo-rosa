import 'package:flutter/material.dart';

import 'package:comanda_vovo_rosa/categorias/models/categoria.dart';
import 'package:comanda_vovo_rosa/categorias/services/categoria_service.dart';
import 'package:comanda_vovo_rosa/commons/formato.dart';
import 'package:comanda_vovo_rosa/commons/mensagens.dart';
import 'package:comanda_vovo_rosa/commons/my_textfield.dart';
import 'package:comanda_vovo_rosa/produtos/models/produto.dart';
import 'package:comanda_vovo_rosa/produtos/services/produto_service.dart';

class ProdutoFormPage extends StatefulWidget {
  const ProdutoFormPage({super.key, this.produto});
  final Produto? produto;

  @override
  State<ProdutoFormPage> createState() => _ProdutoFormPageState();
}

class _ProdutoFormPageState extends State<ProdutoFormPage> {
  final _categorias = CategoriaService().listarTodas();
  final _nome = TextEditingController();
  final _descricao = TextEditingController();
  final _preco = TextEditingController();
  final _estoque = TextEditingController();
  String? _categoriaId;
  bool _disponivel = true;
  bool _salvando = false;

  bool get _edicao => widget.produto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produto;
    if (p != null) {
      _nome.text = p.nome;
      _descricao.text = p.descricao;
      _preco.text = p.preco.toStringAsFixed(2).replaceAll('.', ',');
      _estoque.text = '${p.qtdeEstoque}';
      _categoriaId = p.categoriaId;
      _disponivel = p.disponivel;
    }
  }

  Future<void> _salvar() async {
    final preco = lerValor(_preco.text);
    final estoque = int.tryParse(_estoque.text.trim());
    if (_nome.text.trim().isEmpty || preco == null || estoque == null) {
      mostrarErro(context, 'Nome, preço e estoque são obrigatórios.');
      return;
    }
    final produto = Produto(
      id: widget.produto?.id,
      nome: _nome.text,
      descricao: _descricao.text,
      preco: preco,
      qtdeEstoque: estoque,
      disponivel: _disponivel,
      categoriaId: _categoriaId,
    );
    setState(() => _salvando = true);
    try {
      await ProdutoService().salvar(produto);
      if (!mounted) return;
      mostrarSucesso(context, _edicao ? 'Produto atualizado.' : 'Produto cadastrado.');
      Navigator.of(context).pop();
    } on RegraNegocioException catch (e) {
      if (mounted) mostrarErro(context, e.mensagem);
    } catch (e) {
      if (mounted) mostrarErro(context, 'Os dados não foram salvos: $e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_edicao ? 'Editar Produto' : 'Adicionar Produto')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MyTextField(controller: _nome, labelText: 'Nome *'),
                const SizedBox(height: 12),
                MyTextField(controller: _descricao, labelText: 'Descrição', maxLines: 2),
                const SizedBox(height: 12),
                MyTextField(
                  controller: _preco,
                  labelText: 'Preço (R\$) *',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<Categoria>>(
                  stream: _categorias,
                  builder: (context, snap) {
                    final categorias = snap.data ?? [];
                    if (_categoriaId != null && !categorias.any((c) => c.id == _categoriaId)) {
                      if (snap.hasData) _categoriaId = null;
                    }
                    return DropdownButtonFormField<String?>(
                      key: ValueKey(categorias.length),
                      initialValue: _categoriaId,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.elliptical(15, 15))),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(value: null, child: Text('Sem categoria')),
                        ...categorias.map((c) => DropdownMenuItem<String?>(value: c.id, child: Text(c.descricao))),
                      ],
                      onChanged: (v) => setState(() => _categoriaId = v),
                    );
                  },
                ),
                const SizedBox(height: 12),
                MyTextField(
                  controller: _estoque,
                  labelText: _edicao ? 'Quantidade em estoque *' : 'Estoque inicial *',
                  keyboardType: TextInputType.number,
                  inputFormatters: soNumeros,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Disponível para venda'),
                  value: _disponivel,
                  onChanged: (v) => setState(() => _disponivel = v),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(onPressed: _salvando ? null : _salvar, child: const Text('Salvar')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
