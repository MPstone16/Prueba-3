import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'brand/truck_painter.dart';

/// Indicador de carga de la marca: un camión que cruza una carretera.
class TruckLoader extends StatefulWidget {
  const TruckLoader({super.key, this.message, this.width = 220});

  final String? message;
  final double width;

  @override
  State<TruckLoader> createState() => _TruckLoaderState();
}

class _TruckLoaderState extends State<TruckLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.width * 0.42;
    return Semantics(
      label: widget.message ?? 'Cargando',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.width,
            height: height,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) =>
                  CustomPaint(painter: _RoadScenePainter(_c.value)),
            ),
          ),
          if (widget.message != null) ...[
            const SizedBox(height: 10),
            Text(
              widget.message!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoadScenePainter extends CustomPainter {
  _RoadScenePainter(this.t);

  /// Progreso 0..1 de la animación.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final roadH = size.height * 0.18;
    final roadTop = size.height - roadH;

    // Carretera con líneas que se desplazan hacia atrás.
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, size.width, roadH),
      Paint()..color = AppColors.ink,
    );
    final period = size.width / 5;
    final dash = Paint()..color = AppColors.signal;
    final shift = -(t * 3 % 1) * period;
    for (var x = shift; x < size.width; x += period) {
      canvas.drawRect(
        Rect.fromLTWH(x, roadTop + roadH * 0.42, period * 0.5, roadH * 0.16),
        dash,
      );
    }

    // Camión que cruza de izquierda a derecha con un leve rebote.
    final truckW = size.width * 0.52;
    final truckH = truckW / 2;
    final x = -truckW + (size.width + truckW) * t;
    final bounce = math.sin(t * math.pi * 16).abs() * truckH * 0.03;
    final top = roadTop - truckH * 0.94 - bounce;

    // Líneas de velocidad detrás del camión.
    final speed = Paint()
      ..color = AppColors.ink
      ..strokeWidth = math.max(2, truckH * 0.05)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = top + truckH * (0.35 + i * 0.18);
      final len = truckW * (0.22 - i * 0.04);
      canvas.drawLine(
        Offset(x - len - truckW * 0.04, y),
        Offset(x - truckW * 0.04, y),
        speed,
      );
    }

    canvas.save();
    canvas.translate(x, top);
    TruckPainter(wheelTurns: t * 8).paint(canvas, Size(truckW, truckH));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoadScenePainter old) => old.t != t;
}
