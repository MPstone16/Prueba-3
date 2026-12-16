import 'dart:async';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// Comprueba periódicamente si este teléfono llega al servidor (Supabase).
/// Más rápido que esperar al heartbeat del socket realtime.
class ServerConnectionMonitor {
  ServerConnectionMonitor(
    this._http, {
    this.interval = const Duration(seconds: 5),
  });

  final http.Client _http;
  final Duration interval;

  Future<bool> check() async {
    try {
      final res = await _http
          .get(
            Uri.parse('${AppConfig.supabaseUrl}/rest/v1/'),
            headers: {'apikey': AppConfig.supabaseKey},
          )
          .timeout(const Duration(seconds: 4));
      return res.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  /// Emite true/false cada vez que cambia el estado de la conexión.
  Stream<bool> watch() async* {
    bool? last;
    while (true) {
      final ok = await check();
      if (ok != last) {
        last = ok;
        yield ok;
      }
      await Future<void>.delayed(interval);
    }
  }
}
