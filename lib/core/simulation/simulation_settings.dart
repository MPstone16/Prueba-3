import 'package:flutter/foundation.dart';

/// Modo simulación: permite probar todas las funciones sin sensores ni GPS reales.
class SimulationSettings extends ChangeNotifier {
  bool _enabled = false;
  bool _denyLocation = false;
  bool _failRoute = false;

  /// Acelerómetro y GPS simulados.
  bool get enabled => _enabled;

  /// Simula que el conductor niega el permiso de ubicación.
  bool get denyLocation => _denyLocation;

  /// Simula una falla de la API de rutas.
  bool get failRoute => _failRoute;

  set enabled(bool v) {
    _enabled = v;
    notifyListeners();
  }

  set denyLocation(bool v) {
    _denyLocation = v;
    notifyListeners();
  }

  set failRoute(bool v) {
    _failRoute = v;
    notifyListeners();
  }
}
