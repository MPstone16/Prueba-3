import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../cubit/supervisor_map_cubit.dart';

String _ago(Duration d) {
  if (d.inSeconds < 60) return 'hace ${d.inSeconds} s';
  if (d.inMinutes < 60) return 'hace ${d.inMinutes} min';
  return 'hace ${d.inHours} h ${d.inMinutes % 60} min';
}

/// Insignia del mapa: EN VIVO / SIN SEÑAL / FUERA DE LÍNEA.
class SignalBadge extends StatelessWidget {
  const SignalBadge({super.key, required this.state});

  final SupervisorMapState state;

  @override
  Widget build(BuildContext context) {
    switch (state.signal(AppConfig.signalLostAfter)) {
      case VehicleSignal.lost:
        return NeoBadge(
          'SIN SEÑAL · ${_ago(state.sinceLastPosition!)}',
          icon: Icons.signal_cellular_connected_no_internet_0_bar,
          color: AppColors.danger,
          foreground: AppColors.white,
        );
      case VehicleSignal.offline:
        return const NeoBadge(
          'FUERA DE LÍNEA',
          icon: Icons.power_settings_new,
          color: AppColors.soft,
        );
      case VehicleSignal.live:
      case VehicleSignal.unknown:
        return NeoBadge(
          state.liveUpdates > 0 ? 'EN VIVO · ${state.liveUpdates}' : 'EN VIVO',
          icon: Icons.bolt,
          color: AppColors.ok,
          foreground: AppColors.white,
        );
    }
  }
}

/// Avisos de conexión del supervisor: su propia conexión con el servidor y
/// la señal del vehículo (perdida o conductor fuera de línea).
class SignalBanners extends StatelessWidget {
  const SignalBanners({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupervisorMapCubit, SupervisorMapState>(
      builder: (context, s) {
        final banners = <Widget>[];
        if (!s.serverConnected) {
          banners.add(
            const NeoNotice(
              title: 'SIN CONEXIÓN CON EL SERVIDOR',
              message: 'Este teléfono perdió la conexión. El mapa, los avisos y el chat pueden estar desactualizados. Reintentando automáticamente…',
              icon: Icons.wifi_off,
              color: AppColors.danger,
            ),
          );
        } else {
          switch (s.signal(AppConfig.signalLostAfter)) {
            case VehicleSignal.lost:
              banners.add(
                NeoNotice(
                  title: 'SE PERDIÓ LA SEÑAL DEL VEHÍCULO',
                  message:
                      'No llegan posiciones del conductor desde las ${formatTime(s.position!.recordedAt)} '
                      '(${_ago(s.sinceLastPosition!)}). Su teléfono puede estar sin conexión. '
                      'El mapa muestra la última posición conocida.',
                  icon: Icons.signal_cellular_connected_no_internet_0_bar,
                  color: AppColors.cone,
                ),
              );
            case VehicleSignal.offline:
              banners.add(
                NeoNotice(
                  title: 'CONDUCTOR FUERA DE LÍNEA',
                  message:
                      'El conductor salió de su pantalla a las ${formatTime(s.session!.updatedAt)}. '
                      'No se están enviando posiciones.',
                  icon: Icons.power_settings_new,
                  color: AppColors.soft,
                ),
              );
            case VehicleSignal.live:
            case VehicleSignal.unknown:
              break;
          }
        }
        if (banners.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(children: banners),
        );
      },
    );
  }
}
