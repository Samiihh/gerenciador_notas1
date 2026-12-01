import 'dart:convert';

import 'package:gerenciador_notas/models/nota.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Serviço: separa as regras de armazenamento dos widgets da tela.
class NotaStorageService {
  // a chave funciona como o nome do estapaço onde guardamos o texto
  // Chave antiga guardava apenas uma nota
  static const String chaveAntiga = 'nota_inicial';
  // Chave que identifica a lista no armazenamento local
  static const String chaveNota = 'lista_notas';

  // SharedPreferencesAsync lê e grava valores simples no dispositivo.
  // final impede _perfs receba outra instancia depois de criada
  final SharedPreferencesAsync _perfs = SharedPreferencesAsync();

  //Future<List<Nota>> idica que no futuro vira uma lista.
  // ansync permite que use await durante a leitura do dispositivo
  Future<List<Nota>> listarNotas() async {
    // permitir o texto ou null.
    final String? texto = await _perfs.getString(chaveNota);

    // se não há lista salva, verificamos a nota da aula 1
    if (texto == null) {
      final String? antiga = await _perfs.getString(chaveAntiga);

      // tratando lista null ou com espaço,
      if (antiga == null || antiga.trim().isEmpty) {
        return []; // pode retornar lista vazia caso  esteja null
      }

      // trasnformando a anotação antiga em uma nota completa
      final Nota primeira = Nota(
        // Horario em microssegundos gerar um identificador simples
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: 'Minha primeira nota',
        conteudo: antiga,
      );

      // Salvar a nota no formato novo e remover a chave antiga
      await salvarLista([primeira]);
      await _perfs.remove(chaveAntiga);
      return [primeira]; // Devolvemos a nota convertida
    }

    // JsonDecode tranforma o texto em json em estruturas Dart.
    // List<dynamic> informa que esperamos uma lista
    final List<dynamic> dados = jsonDecode(texto) as List<dynamic>;

    // map() percorrer cada elemento e tranformar em nota
    //.toList() materializa o resultado como lista Dart.
    return dados.map((item) {
      return Nota.fromMap(item as Map<String, dynamic>);
    }).toList();
  }

  // Recebe a lista completa e grava a sua versão atualizada
  Future<void> salvarLista(List<Nota> notas) async {
    // Convertendo cada objeto Nota para Map com o toMap().
    final List<Map<String, dynamic>> dados = notas.map((nota) {
      return nota.toMap();
    }).toList();

    // JsonEncode  tranformamos a lista de Maps em texto Joson
    final String texto = jsonEncode(dados);
    // await aguardar a conclusão da gravação no dispositivo
    await _perfs.setString(chaveNota, texto);
  }

  // Acrecenta um nova nota sem apagar os registros anteriores
  Future<void> adicionarNota(Nota novaNota) async {
    // Primeiro recuperou tudo que estava salvo
    final List<Nota> notas = await listarNotas();
    notas.add(novaNota); // insere a nova nota no fim da lista
    await salvarLista(notas); // Grava a Lista inteira novamente
  }

  // UPDATE:  recebe a nota com o mesmo id e os novos texto.
  Future<void> atualizarNota(Nota notaAtualizada) async {
    final notas = await listarNotas(); // Recuperar os registros
    //indexWhere procura a posição cujo o id correspondente ao informado
    final indice = notas.indexWhere((nota) => nota.id == notaAtualizada.id);

    if (indice == -1) {
      //StateError informa que não é possive editar nota inexistente
      throw StateError('Nota não encontrada');
    }

    // Substitui apenas a nota localizada, mantendo as demais
    notas[indice] = notaAtualizada;
    await salvarLista(notas); // Grava a alteração no dispositivo.
  }

  //Delete: remver um registro usando o identificador unico
  Future<void> excluirNota(String id) async {
    final notas = await listarNotas();
    //removeWhere exlui intens que atendem à condição informada.
    notas.removeWhere((nota) => nota.id == id);
    await salvarLista(notas);
  }
}
