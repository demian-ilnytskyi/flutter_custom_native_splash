import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class UserPlaceCubit extends SafeCubit<UserPlaceState> {
  UserPlaceCubit({
    required ILocationRepository locationRepository,
    required ILocationGeocodingRepository geocodingRepository,
    required IProfileRepository profileRepository,
    @factoryParam this.userId,
  })  : _locationRepository = locationRepository,
        _geocodingRepository = geocodingRepository,
        _profileRepository = profileRepository,
        super(
          const UserPlaceState(status: LoadingStatus.initial, failure: null),
        ) {
    _init();
  }

  final String? userId;

  final ILocationRepository _locationRepository;
  final ILocationGeocodingRepository _geocodingRepository;
  final IProfileRepository _profileRepository;
  StreamSubscription<LocationModel?>? _locationSubscription;

  Future<void> _init() async {
    if (userId == null) {
      _locationSubscription = _locationRepository.location.listen(
        _onLocationChanged,
        onError: (Object error, StackTrace stack) => SomeFailure.value(
          error: error,
          stack: stack,
          tag: 'Quebec xray el',
          tagKey: 'Haven ',
        ),
      );
      await _onLocationChanged(_locationRepository.currentLocation);
    } else {
      final result = await _profileRepository.getUserLocation(userId!);
      result.fold(
        (failure) =>
            emit(state.copyWith(status: LoadingStatus.error, failure: failure)),
        _onLocationChanged,
      );
    }
  }

  Future<void> _onLocationChanged(LocationModel? location) async {
    if (location == null) {
      emit(state.copyWith(place: null, status: LoadingStatus.loaded));
      return;
    }
    emit(state.copyWith(status: LoadingStatus.loading));
    final result = await _geocodingRepository.getPlaceFromCoordinates(
      location.latitude,
      location.longitude,
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(status: LoadingStatus.error, failure: failure)),
      (place) =>
          emit(state.copyWith(status: LoadingStatus.loaded, place: place)),
    );
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
