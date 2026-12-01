
import 'package:gerenciador_notas/providers/notas_providers.dart';
import 'package:gerenciador_notas/screens/nota_form_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // read acessa o Provider SEM observar as mudanças.
    // aqui so quer iniciar o carregamento uma vez
    // O future é iniciado: interface oberserva o resultado
    context.read<NotasProviders>().carregarNotas();
  }

  void _abrirCadastro() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        // cria a tela que sera exibida
        builder: (context) => const NotaFormScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //watch observa as alterações e recontroi esse biuld quando o Provider chamar notifyListeners();
    final estado = context.watch<NotasProviders>();

    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Notas')),
      // A condição escolhe o conteudo mostrado na home
      body: estado.carregando
          ? const Center(child: CircularProgressIndicator())
          : estado.erro != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(estado.erro!),
                  TextButton(
                    onPressed: () {
                      context.read<NotasProviders>().carregarNotas();
                    },
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            )
          : estado.notas.isEmpty
          // sem registro, mostramos uma mensagem
          ? const Center(child: Text('Nenhuma Nota cadastrada.'))
          // ListView.builder cria um item por posição
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: estado.notas.length,
              itemBuilder: (context, index) {
                final nota = estado.notas[index];

                return Card(
                  child: ListTile(
                    title: Text(nota.titulo),
                    subtitle: Text(nota.conteudo),
                    leading: const Icon(Icons.description_outlined),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirCadastro,
        tooltip: 'Cadastrar nota',
        child: const Icon(Icons.add),
      ),
    );
  }
}
