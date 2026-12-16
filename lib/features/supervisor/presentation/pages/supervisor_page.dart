import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../../core/widgets/truck_loader.dart';
import '../../../braking/presentation/cubit/supervisor_alerts_cubit.dart';
import '../../../braking/presentation/widgets/alert_banner.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../eta/presentation/cubit/eta_cubit.dart';
import '../../../eta/presentation/widgets/eta_card.dart';
import '../../../tracking/presentation/cubit/supervisor_map_cubit.dart';
import '../../../tracking/presentation/widgets/vehicle_map.dart';
import '../../../tracking/presentation/widgets/arrival_banner.dart';

/// Pantalla del supervisor: mapa en vivo, tiempo de llegada, avisos y chat.
class SupervisorPage extends StatelessWidget {
  const SupervisorPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SupervisorPage());

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              SupervisorMapCubit(deps.positions, AppConfig.driverId)..start(),
        ),
        BlocProvider(
          create: (_) =>
              SupervisorAlertsCubit(deps.brakes, AppConfig.driverId)..start(),
        ),
        BlocProvider(
          create: (_) => EtaCubit(deps.routes, AppConfig.deliveryPoint),
        ),
      ],
      child: const _SupervisorView(),
    );
  }
}

class _SupervisorView extends StatefulWidget {
  const _SupervisorView();

  @override
  State<_SupervisorView> createState() => _SupervisorViewState();
}

class _SupervisorViewState extends State<_SupervisorView> {
  bool _etaRequestedOnOpen = false;

  void _refreshEta() {
    final p = context.read<SupervisorMapCubit>().state.position;
    context.read<EtaCubit>().refresh(p?.latLng);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SupervisorMapCubit, SupervisorMapState>(
      // Al abrir la pantalla, en cuanto se conoce la posición, se consulta la ruta.
      listenWhen: (a, b) => !_etaRequestedOnOpen && !b.loading,
      listener: (context, s) {
        _etaRequestedOnOpen = true;
        if (s.position != null) {
          context.read<EtaCubit>().refresh(s.position!.latLng);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              NeoRoleHeader(
                role: 'SUPERVISOR',
                subtitle: 'Operaciones · siguiendo a ${AppConfig.driverId}',
                icon: Icons.support_agent,
                color: AppColors.route,
                onExit: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    const AlertBanner(),
                    const ArrivalBanner(),
                    const _MapCard(),
                    const SizedBox(height: 16),
                    EtaCard(onRefresh: _refreshEta),
                    const SizedBox(height: 16),
                    NeoButton(
                      label: 'Abrir chat con conductor',
                      icon: Icons.chat_bubble,
                      color: AppColors.white,
                      onPressed: () =>
                          Navigator.of(context)
                              .push(ChatPage.route(ChatSender.supervisor)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  const _MapCard();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SupervisorMapCubit, SupervisorMapState>(
      builder: (context, s) {
        final p = s.position;
        return NeoBox(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: NeoSectionTitle(
                  'Vehículo en el mapa',
                  icon: Icons.location_on,
                  trailing: NeoBadge(
                    s.liveUpdates > 0
                        ? 'EN VIVO · ${s.liveUpdates}'
                        : 'EN VIVO',
                    icon: Icons.bolt,
                    color: AppColors.ok,
                    foreground: AppColors.white,
                  ),
                ),
              ),
              Container(
                height: 340,
                decoration: const BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(color: AppColors.ink, width: 3),
                  ),
                ),
                child: s.loading
                    ? const Center(
                        child: TruckLoader(message: 'Ubicando el vehículo…'),
                      )
                    : BlocBuilder<EtaCubit, EtaState>(
                        buildWhen: (a, b) => a.estimate != b.estimate,
                        builder: (context, eta) => VehicleMap(
                          vehicle: p?.latLng,
                          delivery: AppConfig.deliveryPoint,
                          route: eta.estimate?.geometry ?? const [],
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Text(
                  s.loading
                      ? 'Cargando posición…'
                      : p == null
                      ? (s.error ?? 'Aún no hay posiciones del conductor.')
                      : 'Última posición: ${formatCoord(p.lat)}, ${formatCoord(p.lng)} · ${formatTime(p.recordedAt)}'
                            '${p.simulated ? ' · simulada' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
