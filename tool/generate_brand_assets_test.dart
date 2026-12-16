// Genera los PNG del logo a partir del mismo CustomPainter que usa la app.
// Ejecutar: flutter test tool/generate_brand_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_application_1/core/theme/app_colors.dart';
import 'package:flutter_application_1/core/widgets/brand/truck_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _render(String path, int size, void Function(Canvas, Size) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder), Size.square(size.toDouble()));
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const dir = 'assets/branding';

  test('ícono completo (legacy) 1024', () async {
    await _render('$dir/icon.png', 1024, (c, s) => const AppLogoPainter().paint(c, s));
  });

  test('primer plano del ícono adaptativo (zona segura)', () async {
    await _render(
      '$dir/icon_foreground.png',
      1024,
      (c, s) => const AppLogoPainter(background: false, border: false, contentScale: 0.62).paint(c, s),
    );
  });

  test('logo de la pantalla nativa (Android < 12)', () async {
    await _render('$dir/splash_logo.png', 768, (c, s) {
      final inset = s.width * 0.08;
      c.drawRect(Rect.fromLTWH(inset * 1.6, inset * 1.6, s.width - inset * 2, s.height - inset * 2),
          Paint()..color = AppColors.ink);
      c.save();
      c.translate(inset, inset);
      const AppLogoPainter().paint(c, Size.square(s.width - inset * 2));
      c.restore();
    });
  });

  test('logo de la pantalla nativa (Android 12+)', () async {
    await _render(
      '$dir/splash_android12.png',
      1152,
      (c, s) => const AppLogoPainter(background: false, border: false, contentScale: 0.6).paint(c, s),
    );
  });
}
