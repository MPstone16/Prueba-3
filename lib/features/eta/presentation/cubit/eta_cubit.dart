import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/route_estimate.dart';
import '../../domain/repositories/route_repository.dart';

enum EtaStatus { waitingPosition, loading, loaded, failure }

class EtaState extends Equatable {
  const EtaState({
    this.status = EtaStatus.waitingPosition,
    this.estimate,
    this.computedAt,
  });

  final EtaStatus status;
  final RouteEstimate? estimate;
  final DateTime? computedAt;

  @override
  List<Object?> get props => [status, estimate, computedAt];
}

class EtaCubit extends Cubit<EtaState> {
  EtaCubit(this._routes, this.destination) : super(const EtaState());

  final RouteRepository _routes;
  final LatLng destination;
  LatLng? _lastFrom;

  /// Consulta la ruta desde [from] (o desde la última posición usada).
  Future<void> refresh([LatLng? from]) async {
    final origin = from ?? _lastFrom;
    if (origin == null) {
      emit(const EtaState());
      return;
    }
    _lastFrom = origin;
    emit(
      EtaState(
        status: EtaStatus.loading,
        estimate: state.estimate,
        computedAt: state.computedAt,
      ),
    );
    try {
      final e = await _routes.estimate(origin, destination);
      if (!isClosed) {
        emit(
          EtaState(
            status: EtaStatus.loaded,
            estimate: e,
            computedAt: DateTime.now(),
          ),
        );
      }
    } catch (_) {
      if (!isClosed) emit(const EtaState(status: EtaStatus.failure));
    }
  }
}
