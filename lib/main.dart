import 'package:gerenciador_notas/providers/notas_providers.dart';
import 'package:gerenciador_notas/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

// Main é o ponto de entrada do app
void main() {
  // runApp coloca o primeiro Widget na tela
  runApp(
    // create cria UMA instancia de NotasProvider para o app
    // Quando não for mais necessaria, o Provider a descarta
    ChangeNotifierProvider(
      create: (context) => NotasProviders(),
      // child recebe a arvore que poderá acessar esse estado.
      child: const GerenciadorNotasApp(),
    ),
  );
}

class GerenciadorNotasApp extends StatelessWidget {
  const GerenciadorNotasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerenciador de Notas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
