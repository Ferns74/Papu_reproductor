import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'settings.dart';
import 'style.dart';
import 'list_reproduccion.dart';
import 'control_audio.dart';
import 'pantalla_principal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Se cargan los ajustes y las listas antes de dibujar nada, para que el
  // tema, el idioma y las listas correctos aparezcan desde el primer momento.
  final ajustes = Ajustes();
  await ajustes.cargar();
  final listas = GestorListas();
  await listas.cargar();

  final manejador = await AudioService.init(
    builder: () => ManejadorAudio(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.papumusic.canal.audio',
      androidNotificationChannelName: 'Papu Music',
      androidNotificationOngoing: true,
    ),
  );
  runApp(MiReproductorApp(
    manejador: manejador,
    ajustes: ajustes,
    listas: listas,
  ));
}

class MiReproductorApp extends StatelessWidget {
  const MiReproductorApp({
    super.key,
    required this.manejador,
    required this.ajustes,
    required this.listas,
  });

  final ManejadorAudio manejador;
  final Ajustes ajustes;
  final GestorListas listas;

  @override
  Widget build(BuildContext context) {
    // Cuando cambian los ajustes (tema o idioma), se redibuja toda la app.
    return ListenableBuilder(
      listenable: ajustes,
      builder: (context, _) {
        return MaterialApp(
          title: 'Papu Music :v',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Roboto',
            colorScheme: ColorScheme.fromSeed(
              seedColor: colorAcento,
              brightness: Brightness.dark,
            ),
          ),
          home: PantallaPrincipal(
            manejador: manejador,
            ajustes: ajustes,
            listas: listas,
          ),
        );
      },
    );
  }
}