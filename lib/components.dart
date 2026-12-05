import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'controlador_music.dart';
import 'style.dart';
import 'list_reproduccion.dart';
import 'text.dart';

/// Panel redondeado semitransparente donde van las filas.
class Tarjeta extends StatelessWidget {
  const Tarjeta({super.key, required this.child, this.resaltada = false});
  final Widget child;
  final bool resaltada;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: resaltada
            ? colorAcento.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// Ícono dentro de un cuadrado de color, para carpetas y listas.
class IconoCuadrado extends StatelessWidget {
  const IconoCuadrado(this.icono, {super.key, this.color});
  final IconData icono;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? colorAcento;
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icono, color: c),
    );
  }
}

//Fila de canción con corazón de favoritos y menú ⋮.
//Si se muestra dentro de una lista, [enLista] permite quitarla de ahí.
class FilaCancion extends StatelessWidget {
  const FilaCancion({
    super.key,
    required this.c,
    required this.cancion,
    required this.sonando,
    required this.onTap,
    this.enLista,
  });

  final ControladorMusica c;
  final SongModel cancion;
  final bool sonando;
  final VoidCallback onTap;
  final ListaReproduccion? enLista;

  @override
  Widget build(BuildContext context) {
    final favorita = c.listas.esFavorita(cancion.data);
    final lista = enLista;

    return Tarjeta(
      resaltada: sonando,
      child: ListTile(
        leading: MiniCaratula(id: cancion.id),
        title: Text(
          cancion.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: sonando ? colorAcento : null,
            fontWeight: sonando ? FontWeight.bold : null,
          ),
        ),
        subtitle: Text(nombreArtista(cancion),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: favorita
                  ? textos.quitarDeFavoritos
                  : textos.agregarAFavoritos,
              icon: Icon(
                favorita ? Icons.favorite : Icons.favorite_border,
                color: favorita ? Colors.redAccent : Colors.white70,
              ),
              onPressed: () => c.listas.alternarFavorita(cancion.data),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              padding: EdgeInsets.zero,
              onSelected: (valor) {
                if (valor == 'agregar') {
                  mostrarSelectorDeLista(context, c, cancion);
                } else if (valor == 'quitar' && lista != null) {
                  c.listas.alternarEnLista(lista, cancion.data);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                    value: 'agregar', child: Text(textos.agregarALista)),
                if (lista != null)
                  PopupMenuItem(
                      value: 'quitar', child: Text(textos.quitarDeEstaLista)),
              ],
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Hoja inferior para elegir en qué listas está una canción.
Future<void> mostrarSelectorDeLista(
    BuildContext context, ControladorMusica c, SongModel cancion) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      // Se redibuja sola cuando cambian las listas, para que las
      // marcas se actualicen al instante.
      return ListenableBuilder(
        listenable: c.listas,
        builder: (ctx, _) {
          final g = c.listas;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const Icon(Icons.add),
                  title: Text(textos.nuevaLista),
                  onTap: () async {
                    final nombre = await pedirNombreDeLista(ctx);
                    if (nombre == null) return;
                    final nueva = await g.crearLista(nombre);
                    if (nueva != null) {
                      await g.alternarEnLista(nueva, cancion.data);
                    }
                  },
                ),
                for (final lista in [g.favoritos, ...g.listas])
                  CheckboxListTile(
                    activeColor: colorAcento,
                    secondary: Icon(lista.id == GestorListas.idFavoritos
                        ? Icons.favorite
                        : Icons.queue_music),
                    title: Text(lista.titulo),
                    value: g.contiene(lista, cancion.data),
                    onChanged: (_) => g.alternarEnLista(lista, cancion.data),
                  ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Diálogo para escribir el nombre de una lista nueva.
/// Devuelve el texto escrito, o null si se cancela.
Future<String?> pedirNombreDeLista(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _DialogoNombreLista(),
  );
}

class _DialogoNombreLista extends StatefulWidget {
  const _DialogoNombreLista();

  @override
  State<_DialogoNombreLista> createState() => _DialogoNombreListaState();
}

class _DialogoNombreListaState extends State<_DialogoNombreLista> {
  final TextEditingController _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(textos.nuevaLista),
      content: TextField(
        controller: _texto,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: textos.nombreDeLista),
        onSubmitted: (valor) => Navigator.pop(context, valor),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(textos.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _texto.text),
          child: Text(textos.crear),
        ),
      ],
    );
  }
}