import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'text.dart';

class ListaReproduccion {
  ListaReproduccion({required this.id, required this.nombre, List<String>? rutas})
      : rutas = rutas ?? [];

  final String id;
  String nombre;
  final List<String> rutas; // rutas de los archivos, en el orden en que se agregaron

  //Favoritos se muestra traducido; las demás listas, con el nombre que les diste.
  String get titulo => id == GestorListas.idFavoritos ? textos.favoritos : nombre;

  Map<String, dynamic> toJson() => {'id': id, 'nombre': nombre, 'rutas': rutas};

  factory ListaReproduccion.fromJson(Map<String, dynamic> json) => ListaReproduccion(
        id: json['id'] as String,
        nombre: json['nombre'] as String,
        rutas: List<String>.from(json['rutas'] as List),
      );
}

class GestorListas extends ChangeNotifier {
  static const idFavoritos = 'favoritos';

  final ListaReproduccion favoritos =
      ListaReproduccion(id: idFavoritos, nombre: '');
  final List<ListaReproduccion> listas = [];

  Future<void> cargar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final texto = prefs.getString('listas');
      if (texto == null) return;
      final datos = jsonDecode(texto) as Map<String, dynamic>;

      favoritos.rutas
        ..clear()
        ..addAll(List<String>.from((datos['favoritos'] as List?) ?? []));
      listas
        ..clear()
        ..addAll(((datos['listas'] as List?) ?? [])
            .map((e) => ListaReproduccion.fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // Si lo guardado está dañado, se empieza con las listas vacías.
    }
  }

  bool esFavorita(String ruta) => favoritos.rutas.contains(ruta);

  bool contiene(ListaReproduccion lista, String ruta) => lista.rutas.contains(ruta);

  /// Agrega la canción a la lista si no estaba, o la quita si ya estaba.
  Future<void> alternarEnLista(ListaReproduccion lista, String ruta) async {
    if (!lista.rutas.remove(ruta)) lista.rutas.add(ruta);
    notifyListeners();
    await _guardar();
  }

  Future<void> alternarFavorita(String ruta) => alternarEnLista(favoritos, ruta);

  Future<ListaReproduccion?> crearLista(String nombre) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) return null;
    final lista = ListaReproduccion(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      nombre: limpio,
    );
    listas.add(lista);
    notifyListeners();
    await _guardar();
    return lista;
  }

  Future<void> eliminarLista(String id) async {
    listas.removeWhere((l) => l.id == id);
    notifyListeners();
    await _guardar();
  }

  Future<void> _guardar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'listas',
        jsonEncode({
          'favoritos': favoritos.rutas,
          'listas': listas.map((l) => l.toJson()).toList(),
        }),
      );
    } catch (_) {
      // Si no se pudo guardar, el cambio vale solo hasta cerrar la app.
    }
  }
}