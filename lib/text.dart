enum Idioma { es, en }

/// La traducción que se está usando ahora. Los ajustes la cambian.
Textos textos = const Textos(Idioma.es);

class Textos {
  const Textos(this.idioma);
  final Idioma idioma;

  String _t(String es, String en) => idioma == Idioma.es ? es : en;

  //Secciones de la app
  String get misCanciones => _t('Mis canciones', 'My songs');
  String get canciones => _t('Canciones', 'Songs');
  String get carpetas => _t('Carpetas', 'Folders');
  String get listas => _t('Listas', 'Playlists');
  String get ajustes => _t('Ajustes', 'Settings');

  //Metodo para ordenar las canciones
  String get ordenar => _t('Ordenar', 'Sort');
  String get nombreAZ => _t('Nombre (A-Z)', 'Name (A-Z)');
  String get nombreZA => _t('Nombre (Z-A)', 'Name (Z-A)');
  String get fechaRecientes => _t('Fecha: más recientes', 'Date: newest first');
  String get fechaAntiguas => _t('Fecha: más antiguas', 'Date: oldest first');

  //Sistema de avisos
  String get necesitoPermiso =>
      _t('Necesito permiso para ver tu música', 'I need permission to see your music');
  String get darPermiso => _t('Dar permiso', 'Grant permission');
  String get sinCanciones => _t('No se encontraron canciones', 'No songs found');
  String get sinResultados => _t('Sin resultados', 'No results');
  String get noSePudoReproducir =>
      _t('No se pudo reproducir esta canción', "Couldn't play this song");
  String get artistaDesconocido => _t('Artista desconocido', 'Unknown artist');

  //Sistema de busqueda y carpetas
  String get buscarCancionesHint =>
      _t('Buscar por nombre o artista', 'Search by title or artist');
  String get buscarEnTodas => _t('Buscar en todas las carpetas', 'Search in all folders');
  String buscarEn(String carpeta) => _t('Buscar en $carpeta', 'Search in $carpeta');
  String get volver => _t('Volver', 'Back');
  String numCanciones(int n) => idioma == Idioma.es
      ? '$n ${n == 1 ? 'canción' : 'canciones'}'
      : '$n ${n == 1 ? 'song' : 'songs'}';

  // Ajustes
  String get tema => _t('Tema', 'Theme');
  String get modoOscuro => _t('Modo oscuro', 'Dark mode');
  String get caratulaAlReproducir => _t('Carátula al reproducir', 'Cover art while playing');
  String get vinilo => _t('Vinilo', 'Vinyl');
  String get cuadrada => _t('Cuadrada', 'Square');
  String get idiomaTitulo => _t('Idioma', 'Language');

  //Listas de reproduccion
  String get favoritos => _t('Favoritos', 'Favorites');
  String get nuevaLista => _t('Nueva lista', 'New playlist');
  String get nombreDeLista => _t('Nombre de la lista', 'Playlist name');
  String get crear => _t('Crear', 'Create');
  String get cancelar => _t('Cancelar', 'Cancel');
  String get eliminar => _t('Eliminar', 'Delete');
  String get eliminarLista => _t('Eliminar lista', 'Delete playlist');
  String eliminarListaPregunta(String nombre) => _t(
      '¿Eliminar "$nombre"? Las canciones no se borran del teléfono.',
      'Delete "$nombre"? The songs are not deleted from your phone.');
  String get listaVacia => _t('Esta lista está vacía', 'This playlist is empty');
  String get listaVaciaAyuda => _t('Agrega canciones desde el menú ⋮ de cada canción.',
      'Add songs from the ⋮ menu of any song.');
  String get favoritosVaciaAyuda => _t('Toca el corazón de una canción para agregarla aquí.',
      'Tap the heart on a song to add it here.');
  String get agregarALista => _t('Agregar a una lista', 'Add to a playlist');
  String get quitarDeEstaLista => _t('Quitar de esta lista', 'Remove from this playlist');
  String get agregarAFavoritos => _t('Agregar a favoritos', 'Add to favorites');
  String get quitarDeFavoritos => _t('Quitar de favoritos', 'Remove from favorites');
}