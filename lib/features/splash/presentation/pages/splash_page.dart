import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/brand/truck_painter.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../../core/widgets/truck_loader.dart';

/// Pantalla de carga inicial (mientras se conecta con el servidor).
class SplashPage extends StatelessWidget {
  const SplashPage({super.key, this.error, this.onRetry});

  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 3),
              const AppLogo(size: 128),
              const SizedBox(height: 24),
              const Text(
                AppConfig.appName,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Del patio del concesionario al punto de entrega',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const Spacer(flex: 2),
              if (error == null)
                const TruckLoader(
                  message: 'Preparando la hoja de ruta…',
                  width: 260,
                )
              else
                NeoNotice(
                  title: 'No se pudo iniciar',
                  message: error!,
                  icon: Icons.cloud_off,
                  actions: [
                    NeoButton(
                      label: 'Reintentar',
                      icon: Icons.refresh,
                      color: AppColors.white,
                      expand: false,
                      compact: true,
                      onPressed: onRetry,
                    ),
                  ],
                ),
              const Spacer(flex: 3),
              const NeoBadge('LOGÍSTICA · TRASLADO DE VEHÍCULOS'),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
