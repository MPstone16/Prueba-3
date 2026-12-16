import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/device_location_repository.dart';
import '../../domain/repositories/driver_session_repository.dart';
import '../../domain/services/arrival_policy.dart';
import '../../domain/usecases/notify_arrival.dart';
import '../../domain/usecases/send_current_position.dart';

enum TrackingStatus {
  initial,
  requesting,
  denied,
  serviceDisabled,
  tracking,
  stopped,
}

class DriverTrackingState extends Equatable {
  const DriverTrackingState({
    this.status = TrackingStatus.initial,
    this.lastSent,
    this.sentCount = 0,
    this.secondsToNext = 0,
    this.error,
    this.deniedForever = false,
    this.simulated = false,
    this.distanceToDelivery,
    this.arrived = false,
  });

  final TrackingStatus status;
  final VehiclePosition? lastSent;
  final int sentCount;
  final int secondsToNext;
  final String? error;
  final bool deniedForever;
  final bool simulated;

  /// Distancia en línea recta al punto de entrega (m).
  final double? distanceToDelivery;

  /// true cuando el vehículo llegó al punto de entrega.
  final bool arrived;

  DriverTrackingState copyWith({
    TrackingStatus? status,
    VehiclePosition? lastSent,
    int? sentCount,
    int? secondsToNext,
    String? error,
    bool clearError = false,
    bool? deniedForever,
    bool? simulated,
    double? distanceToDelivery,
    bool? arrived,
  }) => DriverTrackingState(
    status: status ?? this.status,
    lastSent: lastSent ?? this.lastSent,
    sentCount: sentCount ?? this.sentCount,
    secondsToNext: secondsToNext ?? this.secondsToNext,
    error: clearError ? null : (error ?? this.error),
    deniedForever: deniedForever ?? this.deniedForever,
    simulated: simulated ?? this.simulated,
    distanceToDelivery: distanceToDelivery ?? this.distanceToDelivery,
    arrived: arrived ?? this.arrived,
  );

  @override
  List<Object?> get props => [
    status,
    lastSent,
    sentCount,
    secondsToNext,
    error,
    deniedForever,
    simulated,
    distanceToDelivery,
    arrived,
  ];
}

/// Envía la posición del conductor cada [interval] mientras su pantalla está abierta.
class DriverTrackingCubit extends Cubit<DriverTrackingState> {
  DriverTrackingCubit({
    required this._location,
    required this._sendPosition,
    required this.driverId,
    required this.interval,
    required this._notifyArrival,
    required this.destination,
    this.arrivalPolicy = const ArrivalPolicy(),
    this._sessions,
  }) : super(const DriverTrackingState());

  final DeviceLocationRepository _location;
  final SendCurrentPosition _sendPosition;
  final String driverId;
  final Duration interval;
  final NotifyArrival _notifyArrival;
  final LatLng destination;
  final ArrivalPolicy arrivalPolicy;
  final DriverSessionRepository? _sessions;

  /// Las escrituras de sesión se encadenan para que lleguen en orden
  /// (un "activa" lento no debe pisar el "inactiva" de Salir).
  Future<void> _sessionWrite = Future.value();

  void _setSession(bool active) {
    final sessions = _sessions;
    if (sessions == null) return;
    _sessionWrite = _sessionWrite
        .then((_) => sessions.setActive(driverId, active))
        .catchError((_) {});
  }

  Timer? _sendTimer;
  Timer? _ticker;

  Future<void> start() async {
    _cancelTimers();
    emit(
      state.copyWith(
        status: TrackingStatus.requesting,
        simulated: _location.isSimulated,
        clearError: true,
      ),
    );
    if (_location.isSimulated) _location.resetSimulation();

    final access = await _location.requestAccess();
    if (isClosed || state.status == TrackingStatus.stopped) return;

    if (access != LocationAccessStatus.granted) {
      emit(
        state.copyWith(
          status: access == LocationAccessStatus.serviceDisabled
              ? TrackingStatus.serviceDisabled
              : TrackingStatus.denied,
          deniedForever: access == LocationAccessStatus.deniedForever,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: TrackingStatus.tracking,
        secondsToNext: interval.inSeconds,
      ),
    );
    // Sesión activa: el supervisor distingue "sin señal" de "salió".
    _setSession(true);
    _sendTimer = Timer.periodic(interval, (_) => _send());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed || state.status != TrackingStatus.tracking) return;
      emit(
        state.copyWith(
          secondsToNext: state.secondsToNext > 0 ? state.secondsToNext - 1 : 0,
        ),
      );
    });
    await _send();
  }

  Future<void> _send() async {
    if (isClosed || state.status != TrackingStatus.tracking) return;
    try {
      final p = await _sendPosition(driverId);
      if (isClosed || state.status != TrackingStatus.tracking) return;
      final distance = arrivalPolicy.distanceMeters(p.latLng, destination);
      final justArrived =
          !state.arrived && arrivalPolicy.hasArrived(p.latLng, destination);
      emit(
        state.copyWith(
          lastSent: p,
          sentCount: state.sentCount + 1,
          secondsToNext: interval.inSeconds,
          clearError: true,
          distanceToDelivery: distance,
          arrived: state.arrived || justArrived,
        ),
      );
      // Un solo aviso por sesión, en el momento de la llegada.
      if (justArrived) await _notifyArrival(p).catchError((_) {});
    } catch (e) {
      if (isClosed || state.status != TrackingStatus.tracking) return;
      emit(
        state.copyWith(
          error: 'No se pudo enviar la posición. Se reintentará en el próximo ciclo.',
          secondsToNext: interval.inSeconds,
        ),
      );
    }
  }

  /// Posición para asociar a un evento (frenazo). Null si no hay permiso.
  Future<LatLng?> positionForEvent() async {
    if (state.status != TrackingStatus.tracking) return state.lastSent?.latLng;
    try {
      return await _location.currentLocation().timeout(
        const Duration(seconds: 4),
      );
    } catch (_) {
      return state.lastSent?.latLng;
    }
  }

  Future<void> openSettings() => _location.openSettings();

  /// Deja de enviar posiciones (al salir del rol).
  void stop() {
    if (state.status == TrackingStatus.tracking) {
      _setSession(false);
    }
    _cancelTimers();
    if (!isClosed) emit(state.copyWith(status: TrackingStatus.stopped));
  }

  void _cancelTimers() {
    _sendTimer?.cancel();
    _ticker?.cancel();
    _sendTimer = null;
    _ticker = null;
  }

  @override
  Future<void> close() {
    _cancelTimers();
    return super.close();
  }
}
