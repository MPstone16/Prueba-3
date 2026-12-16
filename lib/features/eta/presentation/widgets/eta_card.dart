import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../../core/widgets/truck_loader.dart';
import '../cubit/eta_cubit.dart';

/// Tarjeta de tiempo estimado de llegada al punto de entrega.
class EtaCard extends StatelessWidget {
  const EtaCard({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EtaCubit, EtaState>(
      builder: (context, s) {
        if (s.status == EtaStatus.failure) {
          return NeoNotice(
            title: 'No se pudo calcular el tiempo de llegada',
            message: 'Ningún servicio de rutas respondió (Valhalla ni OSRM). Verifica la conexión e inténtalo nuevamente.',
            icon: Icons.cloud_off,
            color: AppColors.signal,
            actions: [
              NeoButton(
                label: 'Reintentar',
                icon: Icons.refresh,
                color: AppColors.white,
                expand: false,
                compact: true,
                onPressed: onRefresh,
              ),
            ],
          );
        }
        final e = s.estimate;
        return NeoBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NeoSectionTitle(
                'Tiempo estimado de llegada',
                icon: Icons.timer_outlined,
              ),
              const SizedBox(height: 12),
              if (s.status == EtaStatus.waitingPosition)
                const Text(
                  'Esperando la primera posición del vehículo…',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                )
              else if (s.status == EtaStatus.loading)
                const Center(
                  child: TruckLoader(
                    message: 'Calculando la ruta por carretera…',
                    width: 200,
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _Big(
                        label: 'DISTANCIA',
                        value: e == null
                            ? '…'
                            : formatDistance(e.distanceMeters),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Big(
                        label: 'TIEMPO',
                        value: e == null
                            ? '…'
                            : formatDuration(e.durationSeconds),
                        accent: true,
                      ),
                    ),
                  ],
                ),
              if (e != null && (e.hasToll != null || e.hasHighway != null)) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (e.hasToll != null)
                      NeoBadge(
                        e.hasToll! ? 'CON PEAJE' : 'SIN PEAJE',
                        icon: Icons.toll,
                        color: e.hasToll! ? AppColors.cone : AppColors.white,
                        foreground: e.hasToll!
                            ? AppColors.white
                            : AppColors.ink,
                      ),
                    if (e.hasHighway != null)
                      NeoBadge(
                        e.hasHighway! ? 'USA AUTOPISTA' : 'SIN AUTOPISTA',
                        icon: Icons.add_road,
                        color: AppColors.white,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e == null || s.computedAt == null
                          ? 'Por carretera · Valhalla (principal) / OSRM (respaldo)'
                          : 'Por carretera · ${e.provider} · calculado ${formatTime(s.computedAt!)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  NeoButton(
                    label: 'Actualizar',
                    icon: Icons.refresh,
                    expand: false,
                    compact: true,
                    onPressed: s.status == EtaStatus.loading ? null : onRefresh,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Big extends StatelessWidget {
  const _Big({required this.label, required this.value, this.accent = false});

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      shadow: 0,
      color: accent ? AppColors.signal : AppColors.paper,
      padding: const EdgeInsets.all(10),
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
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
