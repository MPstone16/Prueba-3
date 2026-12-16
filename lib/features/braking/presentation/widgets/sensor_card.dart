import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../cubit/driver_braking_cubit.dart';

/// Lectura del acelerómetro en vivo, con indicación de sensor real o simulado.
class SensorCard extends StatelessWidget {
  const SensorCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverBrakingCubit, DriverBrakingState>(
      buildWhen: (a, b) =>
          a.reading != b.reading ||
          a.sensorError != b.sensorError ||
          a.sensorSimulated != b.sensorSimulated ||
          a.vehicleAtRest != b.vehicleAtRest,
      builder: (context, s) {
        final r = s.reading;
        final ratio = (s.netForce / (AppConfig.brakeThreshold * 1.5)).clamp(
          0.0,
          1.0,
        );
        final over = s.netForce >= AppConfig.brakeThreshold;
        return NeoBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NeoSectionTitle(
                'Acelerómetro',
                icon: Icons.speed,
                trailing: NeoBadge(
                  s.sensorSimulated ? 'SENSOR SIMULADO' : 'SENSOR REAL',
                  icon: s.sensorSimulated ? Icons.science : Icons.sensors,
                  color: s.sensorSimulated ? AppColors.cone : AppColors.ok,
                  foreground: AppColors.white,
                ),
              ),
              if (s.vehicleAtRest && s.sensorSimulated) ...[
                const SizedBox(height: 8),
                const NeoBadge(
                  'VEHÍCULO DETENIDO · SENSOR EN REPOSO',
                  icon: Icons.local_parking,
                  color: AppColors.soft,
                ),
              ],
              const SizedBox(height: 12),
              if (s.sensorError != null)
                Text(
                  s.sensorError!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w800,
                  ),
                )
              else ...[
                Row(
                  children: [
                    _Axis('X', r?.x),
                    const SizedBox(width: 8),
                    _Axis('Y', r?.y),
                    const SizedBox(width: 8),
                    _Axis('Z', r?.z),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'FUERZA NETA',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${s.netForce.toStringAsFixed(2)} m/s²',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: over ? AppColors.danger : AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 18,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.ink, width: 2.5),
                    color: AppColors.paper,
                  ),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final thresholdX = c.maxWidth / 1.5;
                      return Stack(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 90),
                            width: c.maxWidth * ratio,
                            color: over ? AppColors.danger : AppColors.signal,
                          ),
                          Positioned(
                            left: thresholdX,
                            top: 0,
                            bottom: 0,
                            child: Container(width: 3, color: AppColors.ink),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Umbral de frenazo: ${AppConfig.brakeThreshold.toStringAsFixed(1)} m/s² · Lecturas: ${s.readingsCount}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Axis extends StatelessWidget {
  const _Axis(this.axis, this.value);

  final String axis;
  final double? value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NeoBox(
        shadow: 0,
        color: AppColors.paper,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Column(
          children: [
            Text(
              axis,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
            ),
            Text(
              value == null ? '--' : value!.toStringAsFixed(2),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
