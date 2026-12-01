import 'package:gerenciador_notas/models/nota.dart';
import 'package:gerenciador_notas/services/nota_storage_service.dart';
import 'package:material_ui/material_ui.dart';

// Significa que NotasProviders herda o recursos de ChangeNotifier, inclusive notifyListeners();
class NotasProviders extends ChangeNotifier {
  final NotaStorageService _storage = NotaStorageService();

  // Lista privada: outras telas não devem modificá-las diretamente
  List<Nota> _notas = [];
  // indica se a primeira leitura do dispositivo esta em andamento
  bool _carregando = false;
  //Guardar mensagem de erro
  String? _erro;

  //Getters permitir consultar o estado sem expor as variveis
  // List.unmodifiable impede alterações externas por add/remove.
  List<Nota> get notas => List.unmodifiable(_notas);
  bool get carregando => _carregando;
  String? get erro => _erro;

  Future<void> carregarNotas() async {
    // muda o estado ANTES de começar a leitura
    _carregando = true;
    _erro = null;
    // Avisa a home para exibir o indicador de carregamento
    notifyListeners();

    try {
      // esperar o armazenamento responder, sem travar a UI.
      _notas = await _storage.listarNotas();
    } catch (e) {
      // informamos um mensagem  para tela exibir ao ususario;
      _erro = 'Não foi possivel carregar as notas';
    } finally {
      // Finnally excuta tanto quando tiver sucesso tanto em caso de erro
      _carregando = false;

      // avisamos que terminou a leitura e a interface pode atualizar.
      notifyListeners();
    }
  }

  // Recebe um nota pronta e tenta persisti-la (salvar) no dispositivo
  Future<void> adicionarNota(Nota novaNota) async {
    // primeiro grava no dispositivo. Se falhar, a lista visual não sera alterada, evitando mostrar algo que não foi salvo.
    await _storage.adicionarNota(novaNota);
    // após gravar, busca a versão atualizada dos registros.
    _notas = await _storage.listarNotas();
    _erro = null;
    // notificamos os widgets que usam contexr.watch ou Consumer.
    notifyListeners();
  }

  // Update: Solicita a gravação dos novos dados da nota existente
  Future<void> atualizarNotas(Nota notaAtualizada) async {
    await _storage.atualizarNota(notaAtualizada);
    _notas = await _storage.listarNotas(); // busca lista atualizada
    _erro = null;
    notifyListeners(); // Atualiza a home sem recarregar a tela.
  }

  // Delete : solicita ao serviço a remoção da nota escolhida
  Future<void> excluirNota(String id) async {
    await _storage.excluirNota(id);
    _notas = await _storage.listarNotas();
    _erro = null;
    notifyListeners(); // a lista visual deixa de mostrar a nota
  }
}
