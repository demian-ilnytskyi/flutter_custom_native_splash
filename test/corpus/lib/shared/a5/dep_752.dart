import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DashboardWeatherDataBloc
    extends SafeBloc<DashboardWeatherDataEvent, DashboardWeatherDataState> {
  DashboardWeatherDataBloc({
    required IWeatherRepository weatherRepository,
    required UserRepository userRepository,
  }) : _weatherRepository = weatherRepository,
       _userRepository = userRepository,
       super(
         DashboardWeatherDataState.initial(
           displaySettings: WeatherDisplaySettings.fromUserSetting(
             userRepository.currentUserSetting,
           ),
         ),
       ) {
    on<_LoadRequested>(_onLoadRequested);
    on<_DisplaySettingsChanged>(_onDisplaySettingsChanged);
    add(const DashboardWeatherDataEvent.loadRequested());
    _displaySettingsSubscription = _weatherRepository.displaySettingsChanges
        .listen((settings) {
          add(DashboardWeatherDataEvent.displaySettingsChanged(settings));
        });
  }

  final IWeatherRepository _weatherRepository;
  final UserRepository _userRepository;
  StreamSubscription<WeatherDisplaySettings>? _displaySettingsSubscription;

  void _onDisplaySettingsChanged(
    _DisplaySettingsChanged event,
    Emitter<DashboardWeatherDataState> emit,
  ) {
    emit(state.copyWith(displaySettings: event.settings));
    add(const DashboardWeatherDataEvent.loadRequested());
  }

  Future<void> _onLoadRequested(
    _LoadRequested event,
    Emitter<DashboardWeatherDataState> emit,
  ) async {
    if (_userRepository.currentUser.isEmpty) {
      emit(
        state.copyWith(
          weatherStatus: LoadingStatus.loaded,
          weather: null,
          weatherFailure: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        weatherStatus: state.weather == null
            ? LoadingStatus.loading
            : LoadingStatus.loaded,
        weatherFailure: null,
      ),
    );

    final settings = state.displaySettings;
    final result = await _weatherRepository.fetchWeatherSnapshot(
      timezone: settings.timezone,
      openWeatherLang: settings.languageCode.openWeatherLangCode,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          weatherStatus: LoadingStatus.error,
          weatherFailure: failure,
        ),
      ),
      (weather) => emit(
        state.copyWith(
          weatherStatus: LoadingStatus.loaded,
          weather: weather,
          weatherFailure: null,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    unawaited(_displaySettingsSubscription?.cancel());
    return super.close();
  }
}
