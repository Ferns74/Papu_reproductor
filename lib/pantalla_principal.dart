import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'settings.dart';
import 'carpeta.dart';
import 'components.dart';
import 'controlador_music.dart';
import 'style.dart';
import 'list_reproduccion.dart';
import 'control_audio.dart';
import 'pantalla_settings.dart';
import 'pantalla_list.dart';
import 'pantalla_reproduccion.dart';
import 'text.dart';

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({
    super.key,
    required this.manejador,
    required this.ajustes,
    required this.listas,
  });
  final ManejadorAudio manejador;
  final Ajustes ajustes;
  final GestorListas listas;

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  late final ControladorMusica c =
      ControladorMusica(widget.manejador, widget.ajustes, widget.listas);

  // 0 = Canciones, 1 = Carpetas, 2 = Listas, 3 = Ajustes
  int _seccion = 0;

  // Navegación y búsqueda de Carpetas, y lista abierta en Listas. Viven aquí
  // (y no dentro de cada pestaña) para poder manejar el botón de retroceso.
  final List<Carpeta> _subniveles = [];
  final TextEditingController _textoCarpetas = TextEditingController();
  String _busquedaCarpetas = '';
  ListaReproduccion? _listaAbierta;

  @override
  void initState() {
    super.initState();
    c.iniciar();
  }

  @override
  void dispose() {
    _textoCarpetas.dispose();
    c.dispose();
    super.dispose();
  }

  void _limpiarBusquedaCarpetas() {
    _textoCarpetas.clear();
    _busquedaCarpetas = '';
  }

  void _buscarEnCarpetas(String texto) =>
      setState(() => _busquedaCarpetas = texto.trim().toLowerCase());

  void _entrar(Carpeta carpeta) => setState(() {
        _limpiarBusquedaCarpetas();
        _subniveles.add(carpeta);
      });

  void _volver() {
    if (_subniveles.isEmpty) return;
    setState(() {
      _limpiarBusquedaCarpetas();
      _subniveles.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final titulos = [
          textos.misCanciones,
          textos.carpetas,
          textos.listas,
          textos.ajustes,
        ];

        // El retroceso del teléfono solo se intercepta cuando hay algo que
        // deshacer: una búsqueda o subcarpeta (Carpetas), o una lista abierta.
        final enCarpetas = _seccion == 1 &&
            (_subniveles.isNotEmpty || _busquedaCarpetas.isNotEmpty);
        final enListas = _seccion == 2 && _listaAbierta != null;

        return PopScope(
          canPop: !(enCarpetas || enListas),
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (enListas) {
              setState(() => _listaAbierta = null);
            } else if (_busquedaCarpetas.isNotEmpty) {
              setState(_limpiarBusquedaCarpetas);
            } else {
              _volver();
            }
          },
          child: FondoDegradado(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                title: Text(
                  titulos[_seccion],
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 26),
                ),
                actions: [
                  if (_seccion <= 1)
                    PopupMenuButton<Orden>(
                      icon: const Icon(Icons.sort),
                      tooltip: textos.ordenar,
                      initialValue: c.orden,
                      onSelected: c.cambiarOrden,
                      itemBuilder: (_) => [
                        PopupMenuItem(
                            value: Orden.nombreAsc,
                            child: Text(textos.nombreAZ)),
                        PopupMenuItem(
                            value: Orden.nombreDesc,
                            child: Text(textos.nombreZA)),
                        PopupMenuItem(
                            value: Orden.fechaReciente,
                            child: Text(textos.fechaRecientes)),
                        PopupMenuItem(
                            value: Orden.fechaAntigua,
                            child: Text(textos.fechaAntiguas)),
                      ],
                    ),
                ],
              ),
              body: _cuerpo(),
              bottomNavigationBar: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MiniReproductor(c: c),
                  NavigationBar(
                    backgroundColor: Colors.black.withValues(alpha: 0.25),
                    indicatorColor: colorAcento.withValues(alpha: 0.25),
                    selectedIndex: _seccion,
                    onDestinationSelected: (i) =>
                        setState(() => _seccion = i),
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.music_note_outlined),
                        selectedIcon: const Icon(Icons.music_note),
                        label: textos.canciones,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.folder_outlined),
                        selectedIcon: const Icon(Icons.folder),
                        label: textos.carpetas,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.library_music_outlined),
                        selectedIcon: const Icon(Icons.library_music),
                        label: textos.listas,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings),
                        label: textos.ajustes,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _cuerpo() {
    return IndexedStack(
      index: _seccion,
      children: [
        _conEstado(_TabCanciones(c: c)),
        _conEstado(_TabCarpetas(
          c: c,
          subniveles: _subniveles,
          texto: _textoCarpetas,
          busqueda: _busquedaCarpetas,
          onBuscar: _buscarEnCarpetas,
          onEntrar: _entrar,
          onVolver: _volver,
        )),
        _conEstado(TabListas(
          c: c,
          abierta: _listaAbierta,
          onAbrir: (lista) => setState(() => _listaAbierta = lista),
          onVolver: () => setState(() => _listaAbierta = null),
        )),
        PantallaAjustes(ajustes: widget.ajustes),
      ],
    );
  }

  /// Muestra la carga, el aviso de permiso o el contenido, según el estado.
  /// Ajustes no pasa por aquí: se puede abrir aunque no haya música.
  Widget _conEstado(Widget contenido) {
    if (c.cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!c.tienePermiso) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(textos.necesitoPermiso),
            const SizedBox(height: 12),
            FilledButton(onPressed: c.iniciar, child: Text(textos.darPermiso)),
          ],
        ),
      );
    }
    if (c.todas.isEmpty) {
      return Center(child: Text(textos.sinCanciones));
    }
    return contenido;
  }
}

// Pestaña de las canciones
class _TabCanciones extends StatefulWidget {
  const _TabCanciones({required this.c});
  final ControladorMusica c;

  @override
  State<_TabCanciones> createState() => _TabCancionesState();
}

class _TabCancionesState extends State<_TabCanciones> {
  final TextEditingController _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _texto,
            onChanged: c.buscar,
            decoration: InputDecoration(
              hintText: textos.buscarCancionesHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _texto.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _texto.clear();
                        c.buscar('');
                      },
                    ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.08),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: c.visibles.isEmpty
              ? Center(child: Text(textos.sinResultados))
              : ListView.builder(
                  itemCount: c.visibles.length,
                  itemBuilder: (context, i) {
                    final cancion = c.visibles[i];
                    return FilaCancion(
                      c: c,
                      cancion: cancion,
                      sonando: cancion.id == c.actual?.id,
                      onTap: () => _reproducir(context, c.visibles, i),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _reproducir(
      BuildContext context, List<SongModel> lista, int i) async {
    final ok = await widget.c.reproducirLista(lista, i);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(textos.noSePudoReproducir)),
      );
    }
  }
}

// Pestaña de carpetas
class _TabCarpetas extends StatelessWidget {
  const _TabCarpetas({
    required this.c,
    required this.subniveles,
    required this.texto,
    required this.busqueda,
    required this.onBuscar,
    required this.onEntrar,
    required this.onVolver,
  });

  final ControladorMusica c;
  final List<Carpeta> subniveles;
  final TextEditingController texto;
  final String busqueda;
  final ValueChanged<String> onBuscar;
  final ValueChanged<Carpeta> onEntrar;
  final VoidCallback onVolver;

  bool _coincide(SongModel s) =>
      s.title.toLowerCase().contains(busqueda) ||
      nombreArtista(s).toLowerCase().contains(busqueda);

  @override
  Widget build(BuildContext context) {
    final carpeta = subniveles.isEmpty ? c.raiz : subniveles.last;
    final buscando = busqueda.isNotEmpty;

    final resultados = buscando
        ? c.ordenar(carpeta.todasLasCanciones().where(_coincide).toList())
        : <SongModel>[];
    final subs = carpeta.subcarpetas.values.toList()
      ..sort(
          (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    final canciones = c.ordenar(carpeta.canciones);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: texto,
            onChanged: onBuscar,
            decoration: InputDecoration(
              hintText: subniveles.isEmpty
                  ? textos.buscarEnTodas
                  : textos.buscarEn(carpeta.nombre),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: buscando
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        texto.clear();
                        onBuscar('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.08),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        if (subniveles.isNotEmpty)
          Tarjeta(
            child: ListTile(
              leading: const Icon(Icons.arrow_back),
              title: Text(textos.volver),
              subtitle: Text(carpeta.ruta,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: onVolver,
            ),
          ),
        Expanded(
          child: buscando
              ? _listaResultados(resultados)
              : _listaCarpeta(subs, canciones),
        ),
      ],
    );
  }

  Widget _listaResultados(List<SongModel> resultados) {
    if (resultados.isEmpty) {
      return Center(child: Text(textos.sinResultados));
    }
    return ListView.builder(
      itemCount: resultados.length,
      itemBuilder: (context, i) {
        final cancion = resultados[i];
        return FilaCancion(
          c: c,
          cancion: cancion,
          sonando: cancion.id == c.actual?.id,
          onTap: () => c.reproducirLista(resultados, i),
        );
      },
    );
  }

  Widget _listaCarpeta(List<Carpeta> subs, List<SongModel> canciones) {
    return ListView.builder(
      itemCount: subs.length + canciones.length,
      itemBuilder: (context, i) {
        if (i < subs.length) {
          final sub = subs[i];
          return Tarjeta(
            child: ListTile(
              leading: const IconoCuadrado(Icons.folder),
              title: Text(sub.nombre,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(textos.numCanciones(sub.total)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onEntrar(sub),
            ),
          );
        }
        final j = i - subs.length;
        final cancion = canciones[j];
        return FilaCancion(
          c: c,
          cancion: cancion,
          sonando: cancion.id == c.actual?.id,
          onTap: () => c.reproducirLista(canciones, j),
        );
      },
    );
  }
}

// ---------------- Mini reproductor ----------------

class MiniReproductor extends StatelessWidget {
  const MiniReproductor({super.key, required this.c});
  final ControladorMusica c;

  @override
  Widget build(BuildContext context) {
    final cancion = c.actual;
    if (cancion == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PantallaReproduccion(c: c)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                MiniCaratula(id: cancion.id, tamano: 52, redonda: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(cancion.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(nombreArtista(cancion),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.skip_previous),
                  onPressed: c.anterior,
                ),
                StreamBuilder<bool>(
                  stream: c.reproductor.playingStream,
                  builder: (context, snapshot) {
                    final sonando = snapshot.data ?? false;
                    return IconButton.filled(
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        backgroundColor: colorAcento,
                        foregroundColor: colorFondoOscuro,
                      ),
                      icon: Icon(sonando ? Icons.pause : Icons.play_arrow),
                      onPressed: () => sonando
                          ? c.reproductor.pause()
                          : c.reproductor.play(),
                    );
                  },
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.skip_next),
                  onPressed: c.siguiente,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}