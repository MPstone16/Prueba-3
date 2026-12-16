import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/accel_reading.dart';
import '../../domain/entities/brake_event.dart';
import '../../domain/repositories/accelerometer_repository.dart';
import '../../domain/services/brake_detector.dart';
import '../../domain/services/gravity_filter.dart';
import '../../domain/usecases/register_brake.dart';

enum BrakeOutcome { none, isolated, dangerous, error }

class DriverBrakingState extends Equatable {
  const DriverBrakingState({
    this.reading,
    this.netForce = 0,
    this.readingsCount = 0,
    this.sensorSimulated = false,
    this.sensorError,
    this.brakes = const [],
    this.outcome = BrakeOutcome.none,
    this.outcomeMessage,
    this.vehicleAtRest = false,
  });

  final AccelReading? reading;
  final double netForce;
  final int readingsCount;
  final bool sensorSimulated;
  final String? sensorError;

  /// Frenazos registrados en esta sesión (más recientes primero).
  final List<BrakeEvent> brakes;
  final BrakeOutcome outcome;
  final String? outcomeMessage;

  /// Vehículo detenido en el punto de entrega.
  final bool vehicleAtRest;

  DriverBrakingState copyWith({
    AccelReading? reading,
    double? netForce,
    int? readingsCount,
    bool? sensorSimulated,
    String? sensorError,
    List<BrakeEvent>? brakes,
    BrakeOutcome? outcome,
    String? outcomeMessage,
    bool? vehicleAtRest,
  }) => DriverBrakingState(
    reading: reading ?? this.reading,
    netForce: netForce ?? this.netForce,
    readingsCount: readingsCount ?? this.readingsCount,
    sensorSimulated: sensorSimulated ?? this.sensorSimulated,
    sensorError: sensorError ?? this.sensorError,
    brakes: brakes ?? this.brakes,
    outcome: outcome ?? this.outcome,
    outcomeMessage: outcomeMessage ?? this.outcomeMessage,
    vehicleAtRest: vehicleAtRest ?? this.vehicleAtRest,
  );

  @override
  List<Object?> get props => [
    reading,
    netForce,
    readingsCount,
    sensorSimulated,
    sensorError,
    brakes,
    outcome,
    outcomeMessage,
    vehicleAtRest,
  ];
}

/// Lee el acelerómetro, detecta frenazos y los registra.
class DriverBrakingCubit extends Cubit<DriverBrakingState> {
  DriverBrakingCubit({
    required this._accelerometer,
    required this._registerBrake,
    required this.driverId,
    required this.positionProvider,
  }) : super(const DriverBrakingState());

  final AccelerometerRepository _accelerometer;
  final RegisterBrake _registerBrake;
  final String driverId;
  final Future<LatLng?> Function() positionProvider;

  final _filter = GravityFilter();
  final _detector = BrakeDetector();
  StreamSubscription<AccelReading>? _sub;
  DateTime _lastEmit = DateTime.fromMillisecondsSinceEpoch(0);
  int _count = 0;
  double _peak = 0;

  /// Los registros se encadenan para que cada frenazo vea al anterior ya guardado.
  Future<void> _queue = Future.value();

  void start() {
    _accelerometer.setVehicleAtRest(false);
    emit(state.copyWith(sensorSimulated: _accelerometer.isSimulated));
    _sub = _accelerometer.readings().listen(
      _onReading,
      onError: (_) {
        if (isClosed) return;
        emit(
          state.copyWith(
            sensorError: 'Acelerómetro no disponible en este dispositivo. Active el modo simulación en la pantalla de inicio.',
          ),
        );
      },
    );
  }

  void _onReading(AccelReading r) {
    if (isClosed) return;
    _count++;
    final net = _filter.netForce(r);
    if (net > _peak) _peak = net;

    if (_detector.process(net, r.timestamp)) {
      _queue = _queue.then((_) => _register(net, r.timestamp, r.simulated));
    }

    // Refresco de la UI a ~10 Hz.
    if (r.timestamp.difference(_lastEmit).inMilliseconds >= 100) {
      _lastEmit = r.timestamp;
      emit(state.copyWith(reading: r, netForce: _peak, readingsCount: _count));
      _peak = 0;
    }
  }

  /// Botón "Simular frenazo".
  void simulateBrake() => _accelerometer.injectBrake();

  /// El vehículo llegó al destino: el sensor simulado pasa a reposo.
  void setVehicleAtRest(bool atRest) {
    _accelerometer.setVehicleAtRest(atRest);
    if (!isClosed) emit(state.copyWith(vehicleAtRest: atRest));
  }

  Future<void> _register(double magnitude, DateTime at, bool simulated) async {
    try {
      final position = await positionProvider();
      final result = await _registerBrake(
        driverId: driverId,
        magnitude: magnitude,
        detectedAt: at,
        simulated: simulated,
        position: position,
      );
      if (isClosed) return;
      final b = result.brake;
      final message = result.dangerous
          ? 'CONDUCCIÓN BRUSCA: 2 frenazos en menos de 1 minuto. Se avisó al supervisor.'
          : result.previous == null
          ? 'Frenazo aislado registrado. No se avisa al supervisor.'
          : 'Frenazo aislado registrado (el anterior fue hace más de 1 minuto). No se avisa al supervisor.';
      emit(
        state.copyWith(
          brakes: [b, ...state.brakes].take(20).toList(),
          outcome: result.dangerous
              ? BrakeOutcome.dangerous
              : BrakeOutcome.isolated,
          outcomeMessage: message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          outcome: BrakeOutcome.error,
          outcomeMessage:
              'No se pudo registrar el frenazo. Revise la conexión.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
