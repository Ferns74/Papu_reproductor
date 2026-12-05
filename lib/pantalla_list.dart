import 'package:flutter/material.dart';
import 'components.dart';
import 'controlador_music.dart';
import 'list_reproduccion.dart';
import 'text.dart';

class TabListas extends StatelessWidget {
  const TabListas({
    super.key,
    required this.c,
    required this.abierta,
    required this.onAbrir,
    required this.onVolver,
  });

  final ControladorMusica c;
  final ListaReproduccion? abierta; // la lista que se está viendo, o null
  final ValueChanged<ListaReproduccion> onAbrir;
  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    final lista = abierta;
    return lista == null ? _vistaGeneral(context) : _vistaLista(lista);
  }

  // Todas las listas: "Nueva lista", Favoritos y las que crees.
  Widget _vistaGeneral(BuildContext context) {
    final g = c.listas;
    return ListView(
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        Tarjeta(
          child: ListTile(
            leading: const IconoCuadrado(Icons.add),
            title: Text(textos.nuevaLista),
            onTap: () async {
              final nombre = await pedirNombreDeLista(context);
              if (nombre != null) await g.crearLista(nombre);
            },
          ),
        ),
        for (final lista in [g.favoritos, ...g.listas])
          Tarjeta(
            child: ListTile(
              leading: lista.id == GestorListas.idFavoritos
                  ? const IconoCuadrado(Icons.favorite, color: Colors.redAccent)
                  : const IconoCuadrado(Icons.queue_music),
              title: Text(lista.titulo,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle:
                  Text(textos.numCanciones(c.cancionesDe(lista).length)),
              trailing: lista.id == GestorListas.idFavoritos
                  ? const Icon(Icons.chevron_right)
                  : PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (_) async {
                        if (await _confirmarEliminar(context, lista)) {
                          await g.eliminarLista(lista.id);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                            value: 'eliminar', child: Text(textos.eliminar)),
                      ],
                    ),
              onTap: () => onAbrir(lista),
            ),
          ),
      ],
    );
  }

  // Las canciones de una lista.
  Widget _vistaLista(ListaReproduccion lista) {
    final canciones = c.cancionesDe(lista);
    final esFavoritos = lista.id == GestorListas.idFavoritos;

    return Column(
      children: [
        Tarjeta(
          child: ListTile(
            leading: const Icon(Icons.arrow_back),
            title: Text(lista.titulo,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(textos.numCanciones(canciones.length)),
            onTap: onVolver,
          ),
        ),
        Expanded(
          child: canciones.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(textos.listaVacia,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          esFavoritos
                              ? textos.favoritosVaciaAyuda
                              : textos.listaVaciaAyuda,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: canciones.length,
                  itemBuilder: (context, i) {
                    final cancion = canciones[i];
                    return FilaCancion(
                      c: c,
                      cancion: cancion,
                      enLista: lista,
                      sonando: cancion.id == c.actual?.id,
                      onTap: () => c.reproducirLista(canciones, i),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

Future<bool> _confirmarEliminar(
    BuildContext context, ListaReproduccion lista) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(textos.eliminarLista),
      content: Text(textos.eliminarListaPregunta(lista.nombre)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(textos.cancelar),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(textos.eliminar),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}