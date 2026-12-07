import 'dart:async';

import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_places_autocomplete/google_places_autocomplete.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class LocationAutocompleteBloc
    extends SafeBloc<LocationAutocompleteEvent, LocationAutocompleteState> {
  LocationAutocompleteBloc({
    required ILocationAutoCompleteRepository locationAutoCompleteRepository,
  }) : _locationAutoCompleteRepository = locationAutoCompleteRepository,
       super(const LocationAutocompleteState()) {
    on<_Search>(_onSearch);
    on<_Select>(_onSelect);
    on<_SearchAutoComplete>(_onSearchAutoComplete);
    on<_GetDetail>(_onGetDetail);
    on<_CheckValidation>(_onCheckValidation);
  }

  final ILocationAutoCompleteRepository _locationAutoCompleteRepository;
  Timer? _timer;

  Future<void> _onSearch(
    _Search event,
    Emitter<LocationAutocompleteState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LoadingStatus.loading,
        place: event.isInitial
            ? state.place
            : PlaceFieldModel.dirty(event.query),
        isAddress: event.isAddress,
        selectionStatus: LocationAutocompleteEnum.initial,
        selectedFailure: null,
      ),
    );

    _timer?.cancel();
    _timer = null;
    _timer = Timer(const Duration(milliseconds: 500), () {
      add(
        _SearchAutoComplete(
          event.query,
          isAddress: event.isAddress,
          onSelect: event.onSelect,
        ),
      );
    });
  }

  Future<void> _onSearchAutoComplete(
    _SearchAutoComplete event,
    Emitter<LocationAutocompleteState> emit,
  ) async {
    (event.isAddress
            ? await _locationAutoCompleteRepository.getAddressAutoComplete(
                event.query,
              )
            : await _locationAutoCompleteRepository.getCityAutoComplete(
                event.query,
              ))
        .fold(
          (failure) => emit(
            state.copyWith(failure: failure, status: LoadingStatus.error),
          ),
          (predictions) {
            emit(
              state.copyWith(
                items: predictions,
                status: LoadingStatus.loaded,
                failure: null,
                selectedItem: event.onSelect
                    ? state.selectedItem
                    : checkPrediction(predictions: predictions),
              ),
            );
          },
        );
  }

  Prediction? checkPrediction({String? place, List<Prediction>? predictions}) {
    final value = (place ?? state.place.value).toLowerCase();
    return (predictions ?? state.items).firstWhereOrNull((element) {
      return (element.title ?? element.description)?.toLowerCase() == value;
    });
  }

  Future<void> _onSelect(
    _Select event,
    Emitter<LocationAutocompleteState> emit,
  ) async {
    emit(state.copyWith(selectedItem: event.prediction));
    add(
      _Search(
        event.prediction.title ?? event.prediction.description ?? '',
        isAddress: state.isAddress,
        onSelect: true,
      ),
    );
  }

  Future<void> _onGetDetail(
    _GetDetail event,
    Emitter<LocationAutocompleteState> emit,
  ) async {
    emit(state.copyWith(selectionStatus: LocationAutocompleteEnum.geting));
    _validate(emit);
    if (state.selectionStatus == LocationAutocompleteEnum.invalidData) {
      return;
    }
    final result = await _locationAutoCompleteRepository.getPlaceDetails(
      state.selectedItem?.placeId,
    );
    result.fold(
      (l) {
        emit(
          state.copyWith(
            selectedFailure: l,
            selectionStatus: LocationAutocompleteEnum.error,
          ),
        );
      },
      (r) {
        if (r != null) {
          emit(
            state.copyWith(
              itemDetail: r,
              selectionStatus: LocationAutocompleteEnum.success,
            ),
          );
        } else {
          emit(
            state.copyWith(
              selectionStatus: LocationAutocompleteEnum.invalidData,
            ),
          );
        }
      },
    );
  }

  void _onCheckValidation(
    _CheckValidation event,
    Emitter<LocationAutocompleteState> emit,
  ) {
    _validate(emit);
  }

  void _validate(Emitter<LocationAutocompleteState> emit) {
    if (state.selectedItem == null) {
      final select = state.items.firstWhereOrNull(
        (element) =>
            (element.title ?? element.description) == state.place.value,
      );
      if (select == null) {
        emit(
          state.copyWith(selectionStatus: LocationAutocompleteEnum.invalidData),
        );
        return;
      }
    }
  }
}
