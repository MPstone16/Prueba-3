import 'dart:math';

import '../entities/accel_reading.dart';

/// Filtro paso-bajo que estima la gravedad y devuelve la fuerza neta
/// (aceleración lineal) de cada lectura. Así el detector funciona sin
/// importar la orientación del teléfono en el soporte.
class GravityFilter {
  GravityFilter({this.alpha = 0.9});

  final double alpha;
  double? _gx, _gy, _gz;

  /// Devuelve la magnitud de la aceleración sin gravedad, en m/s².
  double netForce(AccelReading r) {
    if (_gx == null) {
      _gx = r.x;
      _gy = r.y;
      _gz = r.z;
      return 0;
    }
    _gx = alpha * _gx! + (1 - alpha) * r.x;
    _gy = alpha * _gy! + (1 - alpha) * r.y;
    _gz = alpha * _gz! + (1 - alpha) * r.z;
    final lx = r.x - _gx!, ly = r.y - _gy!, lz = r.z - _gz!;
    return sqrt(lx * lx + ly * ly + lz * lz);
  }

  void reset() => _gx = _gy = _gz = null;
}
