import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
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
            message: 'El servicio de rutas no respondió. Verifica la conexión e inténtalo nuevamente.',
            icon: Icons.cloud_off,
            color: AppColors.signal,
            actions: [
              NeoButton(
                  label: 'Reintentar',
                  icon: Icons.refresh,
                  color: AppColors.white,
                  expand: false,
                  compact: true,
                  onPressed: onRefresh),
            ],
          );
        }
        final e = s.estimate;
        return NeoBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NeoSectionTitle('Tiempo estimado de llegada', icon: Icons.timer_outlined),
              const SizedBox(height: 12),
              if (s.status == EtaStatus.waitingPosition)
                const Text('Esperando la primera posición del vehículo…',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.muted))
              else
                Row(children: [
                  Expanded(child: _Big(label: 'DISTANCIA', value: e == null ? '…' : formatDistance(e.distanceMeters))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Big(
                          label: 'TIEMPO', value: e == null ? '…' : formatDuration(e.durationSeconds), accent: true)),
                ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: Text(
                    s.computedAt == null
                        ? 'Por carretera · OSRM / OpenStreetMap'
                        : 'Por carretera · OSRM · calculado ${formatTime(s.computedAt!)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ),
                if (s.status == EtaStatus.loading)
                  const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: SizedBox(
                        width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink)),
                  ),
                NeoButton(
                  label: 'Actualizar',
                  icon: Icons.refresh,
                  expand: false,
                  compact: true,
                  onPressed: s.status == EtaStatus.loading ? null : onRefresh,
                ),
              ]),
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
        FittedBox(child: Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
      ]),
    );
  }
}
