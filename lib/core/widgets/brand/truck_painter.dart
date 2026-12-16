import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Camión portavehículos de la marca (vista lateral, mirando a la derecha),
/// dibujado en un lienzo lógico de 200×100.
class TruckPainter extends CustomPainter {
  const TruckPainter({
    this.wheelTurns = 0,
    this.outline = AppColors.ink,
    this.cabColor = AppColors.route,
    this.carColor = AppColors.white,
    this.accent = AppColors.signal,
    this.windowColor = const Color(0xFFBFD3FF),
  });

  /// Vueltas de las ruedas (para animarlas).
  final double wheelTurns;
  final Color outline;
  final Color cabColor;
  final Color carColor;
  final Color accent;
  final Color windowColor;

  static const double logicalWidth = 200;
  static const double logicalHeight = 100;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / logicalWidth, size.height / logicalHeight);
    canvas.save();
    canvas.translate(
      (size.width - logicalWidth * s) / 2,
      (size.height - logicalHeight * s) / 2,
    );
    canvas.scale(s);

    final stroke = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round;
    void shape(Path p, Color c) {
      canvas.drawPath(p, Paint()..color = c);
      canvas.drawPath(p, stroke);
    }

    // Plataforma / chasis.
    shape(
      Path()
        ..addRRect(RRect.fromLTRBR(6, 66, 146, 78, const Radius.circular(3))),
      outline,
    );

    // Auto nuevo sobre la plataforma.
    final car = Path()
      ..moveTo(18, 62)
      ..lineTo(18, 52)
      ..quadraticBezierTo(18, 46, 26, 45)
      ..lineTo(42, 43)
      ..lineTo(56, 30)
      ..lineTo(96, 30)
      ..lineTo(112, 43)
      ..lineTo(124, 46)
      ..quadraticBezierTo(130, 48, 130, 54)
      ..lineTo(130, 62)
      ..close();
    shape(car, carColor);
    shape(
      Path()
        ..moveTo(59, 35)
        ..lineTo(74, 35)
        ..lineTo(74, 43)
        ..lineTo(51, 43)
        ..close(),
      windowColor,
    );
    shape(
      Path()
        ..moveTo(80, 35)
        ..lineTo(93, 35)
        ..lineTo(102, 43)
        ..lineTo(80, 43)
        ..close(),
      windowColor,
    );
    for (final x in [40.0, 108.0]) {
      canvas.drawCircle(Offset(x, 63), 7, Paint()..color = outline);
      canvas.drawCircle(Offset(x, 63), 2.5, Paint()..color = carColor);
    }

    // Cabina.
    final cab = Path()
      ..moveTo(146, 78)
      ..lineTo(146, 34)
      ..quadraticBezierTo(146, 28, 152, 28)
      ..lineTo(172, 28)
      ..quadraticBezierTo(178, 28, 181, 34)
      ..lineTo(192, 54)
      ..lineTo(194, 78)
      ..close();
    shape(cab, cabColor);
    shape(
      Path()
        ..moveTo(159, 36)
        ..lineTo(172, 36)
        ..lineTo(182, 52)
        ..lineTo(159, 52)
        ..close(),
      windowColor,
    );
    canvas.drawRect(
      const Rect.fromLTWH(185, 62, 8, 7),
      Paint()..color = accent,
    );

    // Ruedas del camión.
    for (final x in [34.0, 62.0, 116.0, 170.0]) {
      _wheel(canvas, Offset(x, 83));
    }
    canvas.restore();
  }

  void _wheel(Canvas canvas, Offset c) {
    canvas.drawCircle(c, 11, Paint()..color = outline);
    canvas.drawCircle(c, 5, Paint()..color = accent);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(wheelTurns * 2 * math.pi);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, -9),
      Paint()
        ..color = accent
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(TruckPainter old) =>
      old.wheelTurns != wheelTurns || old.cabColor != cabColor;
}

/// Logo de la app: camión sobre una carretera, en fondo amarillo de señal vial.
/// [contentScale] reduce el dibujo (útil para la zona segura del ícono adaptativo).
class AppLogoPainter extends CustomPainter {
  const AppLogoPainter({
    this.background = true,
    this.border = true,
    this.contentScale = 1,
  });

  final bool background;
  final bool border;
  final double contentScale;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final rect = Offset.zero & Size(side, side);
    if (background) canvas.drawRect(rect, Paint()..color = AppColors.signal);
    if (border) {
      final w = side * 0.05;
      canvas.drawRect(
        rect.deflate(w / 2),
        Paint()
          ..color = AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }

    canvas.save();
    canvas.translate(side / 2, side / 2);
    canvas.scale(contentScale);
    canvas.translate(-side / 2, -side / 2);

    // Carretera con línea discontinua.
    final roadTop = side * 0.60;
    canvas.drawRect(
      Rect.fromLTRB(side * 0.08, roadTop, side * 0.92, roadTop + side * 0.075),
      Paint()..color = AppColors.ink,
    );
    final dash = Paint()..color = AppColors.signal;
    for (var x = side * 0.12; x < side * 0.88; x += side * 0.14) {
      canvas.drawRect(
        Rect.fromLTWH(x, roadTop + side * 0.031, side * 0.07, side * 0.013),
        dash,
      );
    }

    // Camión apoyado sobre la carretera.
    final truckW = side * 0.80;
    final truckH = truckW / 2;
    final top = roadTop - truckH * 0.94;
    const TruckPainter().paint(
      canvas
        ..save()
        ..translate((side - truckW) / 2, top),
      Size(truckW, truckH),
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(AppLogoPainter old) => false;
}

/// Logo como widget.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [BoxShadow(color: AppColors.ink, offset: Offset(5, 5))],
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: const AppLogoPainter(),
      ),
    );
  }
}
