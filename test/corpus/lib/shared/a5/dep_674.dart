import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DashboardModeBloc
    extends SafeBloc<DashboardModeEvent, DashboardModeState> {
  DashboardModeBloc()
      : super(const DashboardModeState(selectedMode: DashboardMode.locked)) {
    on<_ChangeModeEvent>(_onChangeMode);
  }

  void _onChangeMode(_ChangeModeEvent event, Emitter<DashboardModeState> emit) {
    if (state.selectedMode == event.mode) return;
    emit(state.copyWith(selectedMode: event.mode));
  }
}
