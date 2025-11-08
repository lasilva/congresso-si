import 'package:flutter/material.dart';
// Importa o arquivo onde sua tela de cadastro está definida.
// Assumindo que ela está no mesmo diretório 'lib' ou em 'lib/screens/'.
// Ajuste o caminho conforme a localização real da EventRegistrationScreen.
import 'package:integrasi_events/event_registration.dart';

void main() {
  // Inicializa o binding do Flutter, essencial para algumas operações
  // de inicialização, embora frequentemente opcional em apps simples.
  WidgetsFlutterBinding.ensureInitialized();

  // Roda o widget principal do aplicativo.
  runApp(const EventApp());
}

class EventApp extends StatelessWidget {
  const EventApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Configurações básicas do aplicativo
      title: 'Gestão de Eventos MVP',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),

      // Define a tela de cadastro como a tela inicial (home) do app.
      // Você precisará de um Scaffold para envolver a tela.
      home: const EventRegistrationScreen(),

      // Você pode definir rotas futuras aqui, se necessário:
      // initialRoute: '/',
      // routes: {
      //   '/': (context) => const EventRegistrationScreen(),
      //   '/event_list': (context) => const EventListScreen(),
      // },
    );
  }
}
