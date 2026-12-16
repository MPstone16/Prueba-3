import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/position_repository.dart';

class SupervisorMapState extends Equatable {
  const SupervisorMapState({
    this.position,
    this.loading = true,
    this.error,
    this.liveUpdates = 0,
  });

  final VehiclePosition? position;
  final bool loading;
  final String? error;

  /// Cuántas posiciones llegaron en tiempo real desde que se abrió la pantalla.
  final int liveUpdates;

  @override
  List<Object?> get props => [position, loading, error, liveUpdates];
}

/// Mantiene la última posición del vehículo en tiempo real (sin recargar).
class SupervisorMapCubit extends Cubit<SupervisorMapState> {
  SupervisorMapCubit(this._positions, this.driverId)
    : super(const SupervisorMapState());

  final PositionRepository _positions;
  final String driverId;
  StreamSubscription<VehiclePosition>? _sub;

  Future<void> start() async {
    try {
      final latest = await _positions.latest(driverId);
      if (isClosed) return;
      emit(SupervisorMapState(position: latest, loading: false));
    } catch (_) {
      if (isClosed) return;
      emit(
        const SupervisorMapState(
          loading: false,
          error: 'No se pudo cargar la posición del vehículo.',
        ),
      );
    }
    _sub = _positions
        .watchLatest(driverId)
        .listen(
          (p) {
            if (isClosed || p.id == state.position?.id) return;
            emit(
              SupervisorMapState(
                position: p,
                loading: false,
                liveUpdates: state.liveUpdates + 1,
              ),
            );
          },
          onError: (_) {
            if (isClosed) return;
            emit(
              SupervisorMapState(
                position: state.position,
                loading: false,
                liveUpdates: state.liveUpdates,
                error: 'Conexión en tiempo real interrumpida.',
              ),
            );
          },
        );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
