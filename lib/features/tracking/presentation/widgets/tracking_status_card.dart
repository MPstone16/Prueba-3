import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../../core/widgets/truck_loader.dart';
import '../cubit/driver_tracking_cubit.dart';

/// Estado del envío de posición del conductor (o explicación si no hay permiso).
class TrackingStatusCard extends StatelessWidget {
  const TrackingStatusCard({super.key});

  static const permissionExplanation =
      'TrasladoSeguro necesita tu ubicación para que el supervisor vea el vehículo en el mapa durante el '
      'traslado, calcule cuánto falta para llegar al punto de entrega y registre dónde ocurre cada frenazo. '
      'Mientras no concedas el permiso no se envían posiciones, pero puedes seguir usando el sensor y el chat.';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverTrackingCubit, DriverTrackingState>(
      builder: (context, s) {
        final cubit = context.read<DriverTrackingCubit>();
        switch (s.status) {
          case TrackingStatus.initial:
          case TrackingStatus.requesting:
            return const NeoBox(
              child: Center(
                child: TruckLoader(
                  message: 'Solicitando permiso de ubicación…',
                  width: 200,
                ),
              ),
            );
          case TrackingStatus.denied:
            return NeoNotice(
              title: 'Permiso de ubicación denegado',
              message: permissionExplanation,
              icon: Icons.location_off,
              color: AppColors.signal,
              actions: [
                NeoButton(
                  label: 'Volver a pedir permiso',
                  icon: Icons.refresh,
                  color: AppColors.white,
                  expand: false,
                  compact: true,
                  onPressed: cubit.start,
                ),
                if (s.deniedForever)
                  NeoButton(
                    label: 'Abrir ajustes',
                    icon: Icons.settings,
                    color: AppColors.white,
                    expand: false,
                    compact: true,
                    onPressed: cubit.openSettings,
                  ),
              ],
            );
          case TrackingStatus.serviceDisabled:
            return NeoNotice(
              title: 'GPS desactivado',
              message:
                  'Activa la ubicación del teléfono. $permissionExplanation',
              icon: Icons.gps_off,
              actions: [
                NeoButton(
                  label: 'Reintentar',
                  icon: Icons.refresh,
                  color: AppColors.white,
                  expand: false,
                  compact: true,
                  onPressed: cubit.start,
                ),
              ],
            );
          case TrackingStatus.stopped:
            return const NeoBox(
              child: Text(
                'Envío de posición detenido.',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            );
          case TrackingStatus.tracking:
            final p = s.lastSent;
            return NeoBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (s.arrived) ...[
                    const NeoNotice(
                      title: 'LLEGASTE AL PUNTO DE ENTREGA',
                      message: 'Se avisó al supervisor. Entrega el vehículo y presiona "Salir" para terminar el traslado.',
                      icon: Icons.flag,
                      color: AppColors.ok,
                    ),
                    const SizedBox(height: 14),
                  ],
                  NeoSectionTitle(
                    'Posición en vivo',
                    icon: Icons.satellite_alt,
                    trailing: NeoBadge(
                      s.simulated ? 'GPS SIMULADO' : 'GPS REAL',
                      color: s.simulated ? AppColors.cone : AppColors.ok,
                      foreground: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _Metric(label: 'ENVIADAS', value: '${s.sentCount}'),
                      const SizedBox(width: 10),
                      _Metric(
                        label: 'PRÓXIMO ENVÍO',
                        value: '${s.secondsToNext} s',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    p == null
                        ? 'Obteniendo primera posición…'
                        : 'Última: ${formatCoord(p.lat)}, ${formatCoord(p.lng)} · ${formatTime(p.recordedAt)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (s.distanceToDelivery != null && !s.arrived)
                    Text(
                      'Punto de entrega a ${formatDistance(s.distanceToDelivery!)} (línea recta)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  const Text(
                    'Se guarda una posición cada 15 segundos.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (s.error != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      s.error!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            );
        }
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NeoBox(
        color: AppColors.paper,
        shadow: 0,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
