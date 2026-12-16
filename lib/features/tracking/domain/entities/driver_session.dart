import 'package:equatable/equatable.dart';

/// Estado de la sesión del conductor: activa mientras su pantalla envía
/// posiciones; inactiva cuando presiona "Salir".
class DriverSession extends Equatable {
  const DriverSession({
    required this.driverId,
    required this.active,
    required this.updatedAt,
  });

  final String driverId;
  final bool active;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [driverId, active, updatedAt];
}
