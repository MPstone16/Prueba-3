import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../cubit/supervisor_alerts_cubit.dart';

/// Aviso de conducción brusca en la pantalla del supervisor.
class AlertBanner extends StatelessWidget {
  const AlertBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupervisorAlertsCubit, SupervisorAlertsState>(
      builder: (context, s) {
        if (s.pending.isEmpty) return const SizedBox.shrink();
        final a = s.pending.first;
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: NeoBox(
            color: AppColors.danger,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'AVISO: CONDUCCIÓN BRUSCA',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    NeoBadge(formatTime(a.createdAt), color: AppColors.white),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  a.message,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                if (s.pending.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '+${s.pending.length - 1} aviso(s) más sin atender',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                NeoButton(
                  label: 'Entendido',
                  icon: Icons.done,
                  color: AppColors.white,
                  expand: false,
                  compact: true,
                  onPressed: () =>
                      context.read<SupervisorAlertsCubit>().acknowledge(a),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
