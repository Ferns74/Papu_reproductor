import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'style.dart';
import 'text.dart';

class Ajustes extends ChangeNotifier {
  bool _temaOscuro = false;
  bool _vinilo = true;
  Idioma _idioma = Idioma.es;

  bool get temaOscuro => _temaOscuro;
  bool get vinilo => _vinilo;
  Idioma get idioma => _idioma;

  // Lee lo guardado. Se llama una vez, al abrir la app.
  Future<void> cargar() async {
    _idioma = _idiomaDelTelefono(); // valor inicial si aún no elegiste uno
    try {
      final prefs = await SharedPreferences.getInstance();
      _temaOscuro = prefs.getBool('tema_oscuro') ?? false;
      _vinilo = prefs.getBool('vinilo') ?? true;
      final guardado = prefs.getString('idioma');
      if (guardado == 'es') _idioma = Idioma.es;
      if (guardado == 'en') _idioma = Idioma.en;
    } catch (_) {
      // Si falla la lectura, se quedan los valores por defecto.
    }
    _aplicarPaleta();
    _aplicarIdioma();
  }

  Idioma _idiomaDelTelefono() =>
      PlatformDispatcher.instance.locale.languageCode == 'en'
          ? Idioma.en
          : Idioma.es;

  Future<void> cambiarTemaOscuro(bool valor) async {
    _temaOscuro = valor;
    _aplicarPaleta();
    notifyListeners();
    await _guardarBool('tema_oscuro', valor);
  }

  Future<void> cambiarVinilo(bool valor) async {
    _vinilo = valor;
    notifyListeners();
    await _guardarBool('vinilo', valor);
  }

  Future<void> cambiarIdioma(Idioma nuevo) async {
    _idioma = nuevo;
    _aplicarIdioma();
    notifyListeners();
    await _guardarTexto('idioma', nuevo.name);
  }

  void _aplicarPaleta() {
    paletaActual = _temaOscuro ? paletaOscura : paletaAzul;
  }

  void _aplicarIdioma() {
    textos = Textos(_idioma);
  }

  Future<void> _guardarBool(String clave, bool valor) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(clave, valor);
    } catch (_) {}
  }

  Future<void> _guardarTexto(String clave, String valor) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(clave, valor);
    } catch (_) {}
  }
}