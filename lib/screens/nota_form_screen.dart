import 'package:gerenciador_notas/models/nota.dart';
import 'package:gerenciador_notas/providers/notas_providers.dart';
import 'package:gerenciador_notas/widgets/custom_text_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class NotaFormScreen extends StatefulWidget {
  final Nota? nota;
  const NotaFormScreen({super.key, this.nota});
  @override
  State<NotaFormScreen> createState() => _NotaFomrScreenState();
}

class _NotaFomrScreenState extends State<NotaFormScreen> {
  final _tituloController = TextEditingController();
  final _conteudoController = TextEditingController();
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _tituloController.text = widget.nota?.titulo ?? '';
    _conteudoController.text = widget.nota?.conteudo ?? '';
  }

  Future<void> _salvar() async {
    final titulo = _tituloController.text.trim();
    final conteudo = _conteudoController.text.trim();

    if (titulo.isEmpty || conteudo.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Preencha os dois campos')));
      return;
    }

    setState(() => _salvando = true);

    final provider = context.read<NotasProviders>();

    try {
      if (widget.nota == null) {
        final novaNota = Nota(
          id: DateTime.now().microsecondsSinceEpoch
              .toString(), // id personalizado
          titulo: titulo, // titulo da anotação
          conteudo: conteudo, // conteudo da anotação
        );
        await provider.adicionarNota(novaNota);
      } else {
        //Update: mantem o id original e substitui os texto
        final notaEditada = Nota(
          id: widget.nota!.id,
          titulo: titulo,
          conteudo: conteudo,
        );
        await provider.atualizarNotas(notaEditada);
      }

      if (!mounted) return;
      Navigator.pop(context); // volta à home após salvar
    } catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Não foi possivel Salvar.')));

      setState(() => _salvando = false);
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _conteudoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.nota != null;
    return Scaffold(
      appBar: AppBar(title: Text( editando ?'Editar nota ' : 'Cadastrar Nota')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(label: 'Titulo', controller: _tituloController),

            const SizedBox(height: 16),

            CustomTextField(label: 'Conteudo', controller: _conteudoController),

            const SizedBox(height: 20),

            FilledButton(
              onPressed: _salvando ? null : _salvar,
              child: Text(_salvando ? 'Salvando..' : 'Salvar Nota'),
            ),
          ],
        ),
      ),
    );
  }
}
