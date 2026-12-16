import '../../domain/entities/brake_event.dart';
import '../../domain/entities/driving_alert.dart';
import '../../domain/repositories/brake_repository.dart';
import '../datasources/brake_remote_datasource.dart';
import '../models/brake_models.dart';

class BrakeRepositoryImpl implements BrakeRepository {
  BrakeRepositoryImpl(this._remote);

  final BrakeRemoteDataSource _remote;

  @override
  Future<BrakeEvent?> lastBrake(String driverId) => _remote.lastBrake(driverId);

  @override
  Future<BrakeEvent> save(BrakeEvent brake) =>
      _remote.insertBrake(BrakeEventModel.toInsert(brake));

  @override
  Future<void> createAlert(DrivingAlert alert) =>
      _remote.insertAlert(DrivingAlertModel.toInsert(alert));

  @override
  Stream<List<DrivingAlert>> watchAlerts(String driverId) =>
      _remote.watchAlerts(driverId);

  @override
  Future<void> acknowledgeAlert(int id) => _remote.acknowledge(id);
}
