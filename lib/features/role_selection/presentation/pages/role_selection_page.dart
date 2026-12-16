import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/simulation/simulation_settings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/neo_widgets.dart';
import '../../../driver/presentation/pages/driver_page.dart';
import '../../../supervisor/presentation/pages/supervisor_page.dart';

/// Pantalla de inicio: elección de rol y modo simulación.
class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sim = context.read<AppDependencies>().simulation;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            const _Hero(),
            const SizedBox(height: 28),
            const Text(
              '¿CÓMO VAS A TRABAJAR HOY?',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            NeoButton(
              label: 'Entrar como conductor',
              icon: Icons.directions_car_filled,
              color: AppColors.signal,
              onPressed: () => Navigator.of(context).push(DriverPage.route()),
            ),
            const SizedBox(height: 16),
            NeoButton(
              label: 'Entrar como supervisor',
              icon: Icons.map,
              color: AppColors.route,
              foreground: AppColors.white,
              onPressed: () =>
                  Navigator.of(context).push(SupervisorPage.route()),
            ),
            const SizedBox(height: 28),
            _SimulationPanel(settings: sim),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: AppColors.ink,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.signal,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
                child: const Icon(Icons.local_shipping, size: 30),
              ),
              const SizedBox(width: 12),
              const NeoBadge(
                'LOGÍSTICA · TRASLADO DE VEHÍCULOS',
                color: AppColors.white,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            AppConfig.appName,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Del patio del concesionario al punto de entrega, sin choques ni multas.',
            style: TextStyle(
              color: AppColors.soft,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(
              12,
              (i) => Expanded(
                child: Container(
                  height: 8,
                  color: i.isEven ? AppColors.signal : AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SimulationPanel extends StatelessWidget {
  const _SimulationPanel({required this.settings});

  final SimulationSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => NeoBox(
        color: settings.enabled ? AppColors.cone : AppColors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NeoSectionTitle(
              'Modo simulación',
              icon: Icons.science,
              trailing: NeoBadge(
                settings.enabled ? 'ACTIVO' : 'APAGADO',
                color: settings.enabled ? AppColors.ink : AppColors.soft,
                foreground: settings.enabled ? AppColors.signal : AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Para pruebas: reemplaza el acelerómetro y el GPS por datos simulados '
              '(el vehículo avanza del patio al punto de entrega en 5 min).',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                height: 1.3,
              ),
            ),
            const Divider(color: AppColors.ink, thickness: 2, height: 24),
            _Toggle(
              label: 'Sensor y GPS simulados',
              value: settings.enabled,
              onChanged: (v) {
                settings.enabled = v;
                if (!v) settings.denyLocation = false;
              },
            ),
            _Toggle(
              label: 'Negar permiso de ubicación',
              hint: 'Requiere sensor y GPS simulados',
              value: settings.denyLocation,
              onChanged: settings.enabled
                  ? (v) => settings.denyLocation = v
                  : null,
            ),
            _Toggle(
              label: 'Falla Valhalla (rutas principal)',
              value: settings.failValhalla,
              onChanged: (v) => settings.failValhalla = v,
            ),
            _Toggle(
              label: 'Falla OSRM (rutas respaldo)',
              value: settings.failOsrm,
              onChanged: (v) => settings.failOsrm = v,
            ),
          ],
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final String? hint;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (hint != null && onChanged == null)
                  Text(
                    hint!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
