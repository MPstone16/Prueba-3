import '../../../../core/config/app_config.dart';

/// Regla de negocio: dos frenazos en menos de un minuto = conducción peligrosa.
class DangerousDrivingPolicy {
  const DangerousDrivingPolicy({this.window = AppConfig.dangerousWindow});

  final Duration window;

  bool isDangerous({required DateTime? previous, required DateTime current}) {
    if (previous == null) return false;
    final gap = current.difference(previous);
    return !gap.isNegative && gap < window;
  }
}
