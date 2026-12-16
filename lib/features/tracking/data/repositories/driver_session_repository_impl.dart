import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/driver_session.dart';
import '../../domain/repositories/driver_session_repository.dart';

class DriverSessionRepositoryImpl implements DriverSessionRepository {
  DriverSessionRepositoryImpl(this._client);

  final SupabaseClient _client;
  static const _table = 'driver_sessions';

  @override
  Future<void> setActive(String driverId, bool active) =>
      _client.from(_table).upsert({
        'driver_id': driverId,
        'active': active,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

  @override
  Stream<DriverSession?> watch(String driverId) => _client
      .from(_table)
      .stream(primaryKey: ['driver_id'])
      .eq('driver_id', driverId)
      .map(
        (rows) => rows.isEmpty
            ? null
            : DriverSession(
                driverId: rows.first['driver_id'] as String,
                active: rows.first['active'] as bool,
                updatedAt: DateTime.parse(rows.first['updated_at'] as String)
                    .toLocal(),
              ),
      );
}
