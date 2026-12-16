import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';

/// Mapa OpenStreetMap con el vehículo (móvil) y el punto de entrega (fijo).
class VehicleMap extends StatefulWidget {
  const VehicleMap({
    super.key,
    required this.vehicle,
    required this.delivery,
    this.route = const [],
  });

  final LatLng? vehicle;
  final LatLng delivery;
  final List<LatLng> route;

  @override
  State<VehicleMap> createState() => _VehicleMapState();
}

class _VehicleMapState extends State<VehicleMap> {
  final _controller = MapController();
  bool _ready = false;
  bool _fitted = false;

  @override
  void didUpdateWidget(covariant VehicleMap old) {
    super.didUpdateWidget(old);
    if (!_fitted && widget.vehicle != null) _fit();
  }

  void _fit() {
    if (!_ready) return;
    final v = widget.vehicle;
    if (v == null) {
      _controller.move(widget.delivery, 14);
      return;
    }
    _fitted = true;
    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: [v, widget.delivery],
        padding: const EdgeInsets.fromLTRB(56, 80, 56, 40),
        maxZoom: 16,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: widget.vehicle ?? widget.delivery,
            initialZoom: 13,
            onMapReady: () {
              _ready = true;
              _fit();
            },
          ),
          children: [
            TileLayer(
              urlTemplate: AppConfig.osmTileUrl,
              userAgentPackageName: AppConfig.userAgentPackage,
            ),
            if (widget.route.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: widget.route,
                    strokeWidth: 9,
                    color: AppColors.ink,
                  ),
                  Polyline(
                    points: widget.route,
                    strokeWidth: 5,
                    color: AppColors.route,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: widget.delivery,
                  width: 96,
                  height: 64,
                  alignment: Alignment.topCenter,
                  child: const _Pin(
                    label: 'ENTREGA',
                    icon: Icons.flag,
                    color: AppColors.ink,
                    fg: AppColors.signal,
                  ),
                ),
                if (widget.vehicle != null)
                  Marker(
                    point: widget.vehicle!,
                    width: 96,
                    height: 64,
                    alignment: Alignment.topCenter,
                    child: const _Pin(
                      label: 'VEHÍCULO',
                      icon: Icons.directions_car,
                      color: AppColors.signal,
                      fg: AppColors.ink,
                    ),
                  ),
              ],
            ),
            SimpleAttributionLayer.singleLink(
              text: '© OpenStreetMap contributors',
            ),
          ],
        ),
        Positioned(
          right: 8,
          top: 8,
          child: Material(
            color: AppColors.white,
            shape: const RoundedRectangleBorder(
              side: BorderSide(color: AppColors.ink, width: 2),
            ),
            child: IconButton(
              tooltip: 'Centrar',
              icon: const Icon(Icons.center_focus_strong),
              onPressed: () {
                _fitted = false;
                _fit();
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.label,
    required this.icon,
    required this.color,
    required this.fg,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.ink, width: 2.5),
            boxShadow: const [
              BoxShadow(color: AppColors.ink, offset: Offset(3, 3)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 3),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        Container(width: 3, height: 18, color: AppColors.ink),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: 2),
          ),
        ),
      ],
    );
  }
}
