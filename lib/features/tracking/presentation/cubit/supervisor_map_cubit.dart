import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/server_connection_monitor.dart';
import '../../domain/entities/driver_session.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/driver_session_repository.dart';
import '../../domain/repositories/position_repository.dart';

/// Estado de la señal del vehículo visto desde el supervisor.
enum VehicleSignal {
  /// Sin posiciones todavía.
  unknown,

  /// Posiciones recientes.
  live,

  /// La sesión del conductor sigue activa pero no llegan posiciones.
  lost,

  /// El conductor salió de su pantalla con "Salir".
  offline,
}

class SupervisorMapState extends Equatable {
  const SupervisorMapState({
    this.position,
    this.loading = true,
    this.error,
    this.liveUpdates = 0,
    this.session,
    this.serverConnected = true,
    required this.now,
  });

  final VehiclePosition? position;
  final bool loading;
  final String? error;

  /// Cuántas posiciones llegaron en tiempo real desde que se abrió la pantalla.
  final int liveUpdates;
  final DriverSession? session;

  /// false si este teléfono (supervisor) no llega al servidor.
  final bool serverConnected;

  /// Reloj para evaluar la antigüedad de la última posición.
  final DateTime now;

  Duration? get sinceLastPosition =>
      position == null ? null : now.difference(position!.recordedAt);

  VehicleSignal signal(Duration lostAfter) {
    final s = session;
    if (s != null && !s.active) return VehicleSignal.offline;
    final since = sinceLastPosition;
    if (since == null) return VehicleSignal.unknown;
    return since > lostAfter ? VehicleSignal.lost : VehicleSignal.live;
  }

  SupervisorMapState copyWith({
    VehiclePosition? position,
    bool? loading,
    String? error,
    bool clearError = false,
    int? liveUpdates,
    DriverSession? session,
    bool? serverConnected,
    DateTime? now,
  }) => SupervisorMapState(
    position: position ?? this.position,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    liveUpdates: liveUpdates ?? this.liveUpdates,
    session: session ?? this.session,
    serverConnected: serverConnected ?? this.serverConnected,
    now: now ?? this.now,
  );

  @override
  List<Object?> get props => [
    position,
    loading,
    error,
    liveUpdates,
    session,
    serverConnected,
    now,
  ];
}

/// Última posición del vehículo en tiempo real, estado de la señal del
/// conductor y conexión del propio supervisor con el servidor.
class SupervisorMapCubit extends Cubit<SupervisorMapState> {
  SupervisorMapCubit(
    this._positions,
    this.driverId, {
    this._sessions,
    this._connection,
  }) : super(SupervisorMapState(now: DateTime.now()));

  final PositionRepository _positions;
  final DriverSessionRepository? _sessions;
  final ServerConnectionMonitor? _connection;
  final String driverId;
  StreamSubscription<VehiclePosition>? _sub;
  StreamSubscription<DriverSession?>? _sessionSub;
  StreamSubscription<bool>? _connSub;
  Timer? _clock;

  Future<void> start() async {
    // Reloj para detectar la pérdida de señal sin recargar.
    _clock = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!isClosed) emit(state.copyWith(now: DateTime.now()));
    });
    _connSub = _connection?.watch().listen((ok) {
      if (!isClosed) {
        emit(state.copyWith(serverConnected: ok, now: DateTime.now()));
      }
    });
    _sessionSub = _sessions?.watch(driverId).listen((s) {
      if (!isClosed && s != null) emit(state.copyWith(session: s));
    }, onError: (_) {});

    try {
      final latest = await _positions.latest(driverId);
      if (isClosed) return;
      emit(
        state.copyWith(position: latest, loading: false, now: DateTime.now()),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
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
              state.copyWith(
                position: p,
                loading: false,
                liveUpdates: state.liveUpdates + 1,
                clearError: true,
                now: DateTime.now(),
              ),
            );
          },
          onError: (_) {
            if (!isClosed) {
              emit(
                state.copyWith(
                  loading: false,
                  error: 'Conexión en tiempo real interrumpida.',
                ),
              );
            }
          },
        );
  }

  @override
  Future<void> close() async {
    _clock?.cancel();
    await _sub?.cancel();
    await _sessionSub?.cancel();
    await _connSub?.cancel();
    return super.close();
  }
}
