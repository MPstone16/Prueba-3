import 'package:latlong2/latlong.dart';

/// Valores fijos de la aplicación (roles quemados, sin autenticación).
class AppConfig {
  AppConfig._();

  static const appName = 'TrasladoSeguro';

  // Supabase
  static const supabaseUrl = 'https://xwgkcktuilqxzenypdsd.supabase.co';
  static const supabaseKey = 'sb_publishable_QWvFlqKP-Z1f8kx5biKyrA_ag5WwmNu';

  // Conductor / vehículo (valor quemado)
  static const driverId = 'CONDUCTOR-01';
  static const vehicleLabel = 'UNIDAD 01 · AUTO NUEVO';

  // Punto de entrega
  static const deliveryPoint = LatLng(-0.2105, -78.4910);

  // Seguimiento
  static const positionInterval = Duration(seconds: 15);

  /// Sin posiciones nuevas durante este tiempo (3 ciclos) = señal perdida.
  static const signalLostAfter = Duration(seconds: 45);

  // Frenazos
  /// Fuerza neta (sin gravedad) a partir de la cual se considera frenazo brusco, en m/s².
  static const brakeThreshold = 6.0;

  /// Tiempo mínimo entre dos detecciones para no contar el mismo frenazo dos veces.
  static const brakeCooldown = Duration(seconds: 3);

  /// Dos frenazos dentro de esta ventana = conducción peligrosa.
  static const dangerousWindow = Duration(minutes: 1);

  // Rutas: Valhalla (principal) y OSRM (respaldo), servidores públicos gratuitos
  static const valhallaBaseUrl = 'https://valhalla1.openstreetmap.de';
  static const osrmBaseUrl = 'https://router.project-osrm.org';
  static const routeTimeout = Duration(seconds: 8);

  // Mapa (OpenStreetMap)
  static const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const userAgentPackage = 'com.logistica.trasladoseguro';
}
