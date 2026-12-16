import 'package:flutter/foundation.dart';

/// Modo simulación: permite probar todas las funciones sin sensores ni GPS reales.
class SimulationSettings extends ChangeNotifier {
  bool _enabled = false;
  bool _denyLocation = false;
  bool _failValhalla = false;
  bool _failOsrm = false;

  /// Acelerómetro y GPS simulados.
  bool get enabled => _enabled;

  /// Simula que el conductor niega el permiso de ubicación.
  bool get denyLocation => _denyLocation;

  /// Simula la caída del proveedor principal de rutas.
  bool get failValhalla => _failValhalla;

  /// Simula la caída del proveedor de respaldo.
  bool get failOsrm => _failOsrm;

  bool isProviderFailing(String provider) => switch (provider) {
    'Valhalla' => _failValhalla,
    'OSRM' => _failOsrm,
    _ => false,
  };

  set enabled(bool v) {
    _enabled = v;
    notifyListeners();
  }

  set denyLocation(bool v) {
    _denyLocation = v;
    notifyListeners();
  }

  set failValhalla(bool v) {
    _failValhalla = v;
    notifyListeners();
  }

  set failOsrm(bool v) {
    _failOsrm = v;
    notifyListeners();
  }
}
