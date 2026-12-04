import 'dart:io';

import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/imagem_service.dart';
import '../services/open_library_service.dart';

class FormularioPage extends StatefulWidget {
  final Livro? livroInicial;
  final void Function(Livro) onSalvar;
  final OpenLibraryService? busca;
  final ImagemService? imagens;

  const FormularioPage({
    super.key,
    this.livroInicial,
    required this.onSalvar,
    this.busca,
    this.imagens,
  });

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _autorController;
  late String _situacao;

  late final OpenLibraryService _busca = widget.busca ?? OpenLibraryService();
  late final ImagemService _imagens = widget.imagens ?? ImagemService();

  String? _capaPath; // foto atualmente exibida
  String? _capaNova; // foto tirada nesta tela e ainda não salva
  bool _buscando = false;
  bool _salvou = false;

  static const List<String> _situacoes = ['Quero ler', 'Lendo', 'Concluído'];

  bool get _editando => widget.livroInicial != null;

  @override
  void initState() {
    super.initState();
    final livro = widget.livroInicial;
    _tituloController = TextEditingController(text: livro?.titulo ?? '');
    _autorController = TextEditingController(text: livro?.autor ?? '');
    _situacao = livro?.situacao ?? _situacoes.first;
    _capaPath = livro?.capaPath;
  }

  @override
  void dispose() {
    // Saiu sem salvar: não deixa foto órfã no aparelho
    if (!_salvou) _imagens.remover(_capaNova);
    _tituloController.dispose();
    _autorController.dispose();
    super.dispose();
  }

  void _aviso(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _buscar() async {
    final termo = _tituloController.text.trim();
    if (termo.isEmpty) {
      _aviso('Digite o título para buscar.');
      return;
    }
    setState(() => _buscando = true);
    try {
      final sugestoes = await _busca.buscar(termo);
      if (!mounted) return;
      if (sugestoes.isEmpty) {
        _aviso('Nenhum resultado encontrado.');
        return;
      }
      final escolhida = await showModalBottomSheet<SugestaoLivro>(
        context: context,
        builder: (ctx) => ListView(
          shrinkWrap: true,
          children: [
            for (final s in sugestoes)
              ListTile(
                title: Text(s.titulo),
                subtitle: Text(s.autor),
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      );
      if (escolhida != null) {
        _tituloController.text = escolhida.titulo;
        _autorController.text = escolhida.autor;
      }
    } on ServicoFalha catch (e) {
      if (mounted) _aviso(e.mensagem);
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _descartarNovaCapa() async {
    if (_capaNova != null) {
      await _imagens.remover(_capaNova);
      _capaNova = null;
    }
  }

  Future<void> _tirarFoto() async {
    final r = await _imagens.tirarFoto();
    if (!mounted) return;
    switch (r.tipo) {
      case ResultadoFoto.capturada:
        await _descartarNovaCapa();
        setState(() {
          _capaPath = r.caminho;
          _capaNova = r.caminho;
        });
      case ResultadoFoto.cancelada:
        break;
      case ResultadoFoto.negada:
        _aviso(
          'Sem permissão para usar a câmera. Você pode salvar o livro '
          'sem foto ou liberar o acesso nas Configurações do aparelho.',
        );
      case ResultadoFoto.indisponivel:
        _aviso('Câmera indisponível. Você pode salvar o livro sem foto.');
    }
  }

  Future<void> _removerFoto() async {
    await _descartarNovaCapa();
    if (!mounted) return;
    setState(() => _capaPath = null);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    // Se a foto original foi trocada ou removida, apaga o arquivo antigo
    final original = widget.livroInicial?.capaPath;
    if (original != null && original != _capaPath) {
      await _imagens.remover(original);
    }

    final livro = Livro(
      id:
          widget.livroInicial?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: _tituloController.text.trim(),
      autor: _autorController.text.trim(),
      situacao: _situacao,
      ownerId: widget.livroInicial?.ownerId ?? '',
      capaPath: _capaPath,
    );

    _salvou = true;
    widget.onSalvar(livro);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar livro' : 'Novo livro')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                key: const Key('campo_titulo'),
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Informe o título';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: _buscando
                    ? const Padding(
                        padding: EdgeInsets.all(8),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : TextButton.icon(
                        key: const Key('botao_buscar'),
                        onPressed: _buscar,
                        icon: const Icon(Icons.search),
                        label: const Text('Buscar dados do livro'),
                      ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('campo_autor'),
                controller: _autorController,
                decoration: const InputDecoration(
                  labelText: 'Autor',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Informe o autor';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _situacao,
                decoration: const InputDecoration(
                  labelText: 'Situação',
                  border: OutlineInputBorder(),
                ),
                items: _situacoes
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _situacao = v);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Foto da capa (opcional)',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              if (_capaPath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(_capaPath!),
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const Icon(Icons.broken_image, size: 48),
                  ),
                ),
              Row(
                children: [
                  OutlinedButton.icon(
                    key: const Key('botao_foto'),
                    onPressed: _tirarFoto,
                    icon: const Icon(Icons.photo_camera),
                    label: Text(
                      _capaPath == null ? 'Tirar foto' : 'Trocar foto',
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_capaPath != null)
                    TextButton(
                      key: const Key('botao_remover_foto'),
                      onPressed: _removerFoto,
                      child: const Text('Remover foto'),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('botao_salvar'),
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: Text(_editando ? 'Salvar alterações' : 'Adicionar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
