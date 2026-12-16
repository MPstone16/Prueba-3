import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../braking/presentation/cubit/driver_braking_cubit.dart';
import '../../../braking/presentation/widgets/brake_log.dart';
import '../../../braking/presentation/widgets/sensor_card.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../tracking/presentation/cubit/driver_tracking_cubit.dart';
import '../../../tracking/presentation/widgets/tracking_status_card.dart';

/// Pantalla del conductor: comparte posición, detecta frenazos y abre el chat.
class DriverPage extends StatelessWidget {
  const DriverPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const DriverPage());

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => DriverTrackingCubit(
            location: deps.deviceLocation,
            sendPosition: deps.sendCurrentPosition,
            driverId: AppConfig.driverId,
            interval: AppConfig.positionInterval,
            notifyArrival: deps.notifyArrival,
            destination: AppConfig.deliveryPoint,
            sessions: deps.driverSessions,
          )..start(),
        ),
        BlocProvider(
          create: (ctx) => DriverBrakingCubit(
            accelerometer: deps.accelerometer,
            registerBrake: deps.registerBrake,
            driverId: AppConfig.driverId,
            positionProvider: () =>
                ctx.read<DriverTrackingCubit>().positionForEvent(),
          )..start(),
        ),
      ],
      child: const _DriverView(),
    );
  }
}

class _DriverView extends StatelessWidget {
  const _DriverView();

  void _exit(BuildContext context) {
    // Deja de enviar posiciones antes de volver al inicio.
    context.read<DriverTrackingCubit>().stop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) context.read<DriverTrackingCubit>().stop();
      },
      // Al llegar al punto de entrega el vehículo se detiene: sensor simulado en reposo.
      child: BlocListener<DriverTrackingCubit, DriverTrackingState>(
        listenWhen: (a, b) => !a.arrived && b.arrived,
        listener: (context, _) =>
            context.read<DriverBrakingCubit>().setVehicleAtRest(true),
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                NeoRoleHeader(
                  role: 'CONDUCTOR',
                  subtitle: '${AppConfig.driverId} · ${AppConfig.vehicleLabel}',
                  icon: Icons.directions_car_filled,
                  color: AppColors.signal,
                  onExit: () => _exit(context),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    children: [
                      const TrackingStatusCard(),
                      const SizedBox(height: 16),
                      const SensorCard(),
                      const SizedBox(height: 16),
                      NeoButton(
                        label: 'Simular frenazo',
                        icon: Icons.car_crash,
                        color: AppColors.cone,
                        foreground: AppColors.white,
                        onPressed: () =>
                            context.read<DriverBrakingCubit>().simulateBrake(),
                      ),
                      const SizedBox(height: 16),
                      const BrakeLog(),
                      const SizedBox(height: 16),
                      NeoButton(
                        label: 'Abrir chat con supervisor',
                        icon: Icons.chat_bubble,
                        color: AppColors.white,
                        onPressed: () =>
                            Navigator.of(context)
                                .push(ChatPage.route(ChatSender.conductor)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
