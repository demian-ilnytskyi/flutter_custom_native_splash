import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class DataLoadExampleBloc
    extends SafeBloc<DataLoadExampleEvent, DataLoadExampleState> {
  DataLoadExampleBloc({
    required IDataLoadExampleRepository dataLoadExampleRepository,
  })  : _dataLoadExampleRepository = dataLoadExampleRepository,
        super(const DataLoadExampleState()) {
    on<DataLoadExampleEvent>(_onLoadMore);

    add(const DataLoadExampleEvent.loadMore());
  }
  final IDataLoadExampleRepository _dataLoadExampleRepository;

  int? _firstLoadCount;

  Future<void> _onLoadMore(
    DataLoadExampleEvent event,
    Emitter<DataLoadExampleState> emit,
  ) async {
    if (state.status == LoadingStatus.loading) return;
    if (!state.hasMore && !event.refresh) return;

    if (event.refresh) {
      emit(
        state.copyWith(
          status: LoadingStatus.loading,
          dataLoadExamples: [],
          hasMore: true,
        ),
      );
    } else {
      emit(state.copyWith(status: LoadingStatus.loading));
    }

    final result = await _dataLoadExampleRepository.getDataLoadExamples(
      offset: state.dataLoadExamples.length,
    );
    result.fold(
      (l) => emit(state.copyWith(status: LoadingStatus.error, failure: l)),
      (dataLoadExamples) {
        if (event.refresh || _firstLoadCount == null) {
          _firstLoadCount = dataLoadExamples.length;
        }
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            dataLoadExamples: [...state.dataLoadExamples, ...dataLoadExamples],
            hasMore: dataLoadExamples.length >= (_firstLoadCount ?? 1) &&
                dataLoadExamples.length > 8,
          ),
        );
      },
    );
  }
}
