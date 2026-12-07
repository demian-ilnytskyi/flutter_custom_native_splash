import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class EventCountsBloc extends SafeBloc<EventCountsEvent, EventCountsState> {
  EventCountsBloc({required IEventRepository eventsRepository})
      : _eventsRepository = eventsRepository,
        super(const EventCountsState()) {
    on<_LoadCounts>(_onLoadCounts);
    on<_CreateEvent>(_onCreateEvent);
    on<_DeleteEvent>(_onDeleteEvent);

    add(const EventCountsEvent.loadCounts());
  }

  final IEventRepository _eventsRepository;

  Future<void> _onLoadCounts(
    _LoadCounts event,
    Emitter<EventCountsState> emit,
  ) async {
    unawaited(_loadCache(emit));
    emit(state.copyWith(status: LoadingStatus.loading));
    final result = await _eventsRepository.getEventCounts();
    result.fold(
      (l) => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: l,
          fromCache: false,
        ),
      ),
      (counts) => emit(
        state.copyWith(
          status: LoadingStatus.loaded,
          counts: counts,
          fromCache: false,
        ),
      ),
    );
  }

  void _onCreateEvent(_CreateEvent event, Emitter<EventCountsState> emit) {
    emit(
      state.copyWith(
        counts: (state.counts ?? const EventCountsModel()).copyWith(
          created: (state.counts?.created ?? 0) + 1,
        ),
      ),
    );
  }

  void _onDeleteEvent(_DeleteEvent event, Emitter<EventCountsState> emit) {
    final currentCreated = state.counts?.created ?? 0;
    emit(
      state.copyWith(
        counts: (state.counts ?? const EventCountsModel()).copyWith(
          created: currentCreated > 0 ? currentCreated - 1 : 0,
        ),
      ),
    );
  }

  Future<void> _loadCache(Emitter<EventCountsState> emit) async {
    final cachedCounts = await _eventsRepository.getCacheEventCounts();
    if (!emit.isDone && cachedCounts != null && state.counts == null) {
      emit(
        state.copyWith(
          status: LoadingStatus.loaded,
          counts: cachedCounts,
          fromCache: true,
        ),
      );
    }
  }
}
