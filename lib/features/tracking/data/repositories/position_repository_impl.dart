import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/position_repository.dart';
import '../datasources/position_remote_datasource.dart';
import '../models/vehicle_position_model.dart';

class PositionRepositoryImpl implements PositionRepository {
  PositionRepositoryImpl(this._remote);

  final PositionRemoteDataSource _remote;

  @override
  Future<void> save(VehiclePosition position) =>
      _remote.insert(VehiclePositionModel.toInsert(position));

  @override
  Future<VehiclePosition?> latest(String driverId) => _remote.latest(driverId);

  @override
  Stream<VehiclePosition> watchLatest(String driverId) =>
      _remote.watchLatest(driverId);
}
