import 'package:flutter/material.dart';
import 'settings.dart';
import 'text.dart';

class PantallaAjustes extends StatelessWidget {
  const PantallaAjustes({super.key, required this.ajustes});
  final Ajustes ajustes;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ajustes,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          children: [
            _Titulo(textos.tema),
            _Panel(
              child: SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: Text(textos.modoOscuro),
                value: ajustes.temaOscuro,
                onChanged: ajustes.cambiarTemaOscuro,
              ),
            ),
            const SizedBox(height: 24),
            _Titulo(textos.caratulaAlReproducir),
            _Panel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.album),
                          label: Text(textos.vinilo),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.crop_square),
                          label: Text(textos.cuadrada),
                        ),
                      ],
                      selected: {ajustes.vinilo},
                      onSelectionChanged: (seleccion) =>
                          ajustes.cambiarVinilo(seleccion.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _Titulo(textos.idiomaTitulo),
            _Panel(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SegmentedButton<Idioma>(
                  segments: const [
                    ButtonSegment(
                      value: Idioma.es,
                      icon: Icon(Icons.language),
                      label: Text('Español'),
                    ),
                    ButtonSegment(
                      value: Idioma.en,
                      icon: Icon(Icons.language),
                      label: Text('English'),
                    ),
                  ],
                  selected: {ajustes.idioma},
                  onSelectionChanged: (seleccion) =>
                      ajustes.cambiarIdioma(seleccion.first),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white70,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}