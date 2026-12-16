import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/driving_alert.dart';
import '../../domain/repositories/brake_repository.dart';

class SupervisorAlertsState extends Equatable {
  const SupervisorAlertsState({this.pending = const []});

  /// Alertas no atendidas (más recientes primero).
  final List<DrivingAlert> pending;

  @override
  List<Object?> get props => [pending];
}

/// Escucha en tiempo real las alertas de conducción brusca.
class SupervisorAlertsCubit extends Cubit<SupervisorAlertsState> {
  SupervisorAlertsCubit(this._brakes, this.driverId)
    : super(const SupervisorAlertsState());

  final BrakeRepository _brakes;
  final String driverId;
  StreamSubscription<List<DrivingAlert>>? _sub;

  void start() {
    _sub = _brakes.watchAlerts(driverId).listen((alerts) {
      if (isClosed) return;
      emit(
        SupervisorAlertsState(
          pending: alerts.where((a) => !a.acknowledged).toList(),
        ),
      );
    }, onError: (_) {});
  }

  Future<void> acknowledge(DrivingAlert alert) async {
    if (alert.id == null) return;
    emit(
      SupervisorAlertsState(
        pending: state.pending.where((a) => a.id != alert.id).toList(),
      ),
    );
    try {
      await _brakes.acknowledgeAlert(alert.id!);
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
