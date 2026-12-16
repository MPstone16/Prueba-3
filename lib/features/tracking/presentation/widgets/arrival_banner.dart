import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../domain/services/arrival_policy.dart';
import '../cubit/supervisor_map_cubit.dart';

/// Aviso en vivo para el supervisor cuando la última posición del vehículo
/// está en el punto de entrega.
class ArrivalBanner extends StatelessWidget {
  const ArrivalBanner({super.key, this.policy = const ArrivalPolicy()});

  final ArrivalPolicy policy;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupervisorMapCubit, SupervisorMapState>(
      buildWhen: (a, b) => a.position != b.position,
      builder: (context, s) {
        final p = s.position;
        if (p == null ||
            !policy.hasArrived(p.latLng, AppConfig.deliveryPoint)) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: NeoNotice(
            title: 'VEHÍCULO EN EL PUNTO DE ENTREGA',
            message:
                '${p.driverId} llegó al punto de entrega. Última posición a las ${formatTime(p.recordedAt)} '
                '(a ${formatDistance(policy.distanceMeters(p.latLng, AppConfig.deliveryPoint))} del punto).',
            icon: Icons.flag,
            color: AppColors.ok,
          ),
        );
      },
    );
  }
}
