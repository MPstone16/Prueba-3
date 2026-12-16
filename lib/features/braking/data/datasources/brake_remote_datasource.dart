import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/brake_models.dart';

class BrakeRemoteDataSource {
  BrakeRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<BrakeEventModel?> lastBrake(String driverId) async {
    final row = await _client
        .from('brakes')
        .select()
        .eq('driver_id', driverId)
        .order('detected_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : BrakeEventModel.fromJson(row);
  }

  Future<BrakeEventModel> insertBrake(Map<String, dynamic> row) async {
    final saved = await _client.from('brakes').insert(row).select().single();
    return BrakeEventModel.fromJson(saved);
  }

  Future<void> insertAlert(Map<String, dynamic> row) =>
      _client.from('alerts').insert(row);

  Stream<List<DrivingAlertModel>> watchAlerts(String driverId) => _client
      .from('alerts')
      .stream(primaryKey: ['id'])
      .eq('driver_id', driverId)
      .order('created_at', ascending: false)
      .limit(20)
      .map((rows) => rows.map(DrivingAlertModel.fromJson).toList());

  Future<void> acknowledge(int id) =>
      _client.from('alerts').update({'acknowledged': true}).eq('id', id);
}
