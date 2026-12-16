import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/vehicle_position_model.dart';

class PositionRemoteDataSource {
  PositionRemoteDataSource(this._client);

  final SupabaseClient _client;
  static const _table = 'positions';

  Future<void> insert(Map<String, dynamic> row) =>
      _client.from(_table).insert(row);

  Future<VehiclePositionModel?> latest(String driverId) async {
    final row = await _client
        .from(_table)
        .select()
        .eq('driver_id', driverId)
        .order('id', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : VehiclePositionModel.fromJson(row);
  }

  Stream<VehiclePositionModel> watchLatest(String driverId) {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('driver_id', driverId)
        .order('id', ascending: false)
        .limit(1)
        .where((rows) => rows.isNotEmpty)
        .map((rows) => VehiclePositionModel.fromJson(rows.first));
  }
}
