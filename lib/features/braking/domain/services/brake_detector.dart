import '../../../../core/config/app_config.dart';

/// Decide si una fuerza neta corresponde a un frenazo brusco.
/// Usa un tiempo de enfriamiento para no contar el mismo frenazo varias veces.
class BrakeDetector {
  BrakeDetector({
    this.threshold = AppConfig.brakeThreshold,
    this.cooldown = AppConfig.brakeCooldown,
  });

  final double threshold;
  final Duration cooldown;
  DateTime? _lastDetection;

  bool process(double netForce, DateTime at) {
    if (netForce < threshold) return false;
    final last = _lastDetection;
    if (last != null && at.difference(last) < cooldown) return false;
    _lastDetection = at;
    return true;
  }
}
