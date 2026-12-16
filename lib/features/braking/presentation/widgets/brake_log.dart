import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../cubit/driver_braking_cubit.dart';

/// Resultado del último frenazo y bitácora de la sesión.
class BrakeLog extends StatelessWidget {
  const BrakeLog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DriverBrakingCubit, DriverBrakingState>(
      buildWhen: (a, b) =>
          a.brakes != b.brakes || a.outcomeMessage != b.outcomeMessage,
      builder: (context, s) {
        final danger = s.outcome == BrakeOutcome.dangerous;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s.outcomeMessage != null) ...[
              NeoBox(
                color: switch (s.outcome) {
                  BrakeOutcome.dangerous => AppColors.danger,
                  BrakeOutcome.error => AppColors.soft,
                  _ => AppColors.signal,
                },
                child: Row(
                  children: [
                    Icon(
                      danger ? Icons.warning_amber : Icons.check_circle_outline,
                      color: danger ? AppColors.white : AppColors.ink,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.outcomeMessage!,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: danger ? AppColors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            NeoBox(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NeoSectionTitle(
                    'Frenazos registrados',
                    icon: Icons.list_alt,
                    trailing: NeoBadge('${s.brakes.length}'),
                  ),
                  const SizedBox(height: 8),
                  if (s.brakes.isEmpty)
                    const Text(
                      'Sin frenazos en esta sesión.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else
                    for (final b in s.brakes)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: AppColors.soft, width: 2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              formatTime(b.detectedAt),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${b.magnitude.toStringAsFixed(1)} m/s² · '
                                '${b.hasPosition ? '${formatCoord(b.lat!)}, ${formatCoord(b.lng!)}' : 'sin posición'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            NeoBadge(
                              b.alertTriggered ? 'ALERTA' : 'AISLADO',
                              color: b.alertTriggered
                                  ? AppColors.danger
                                  : AppColors.white,
                              foreground: b.alertTriggered
                                  ? AppColors.white
                                  : AppColors.ink,
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
