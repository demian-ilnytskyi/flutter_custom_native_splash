import 'package:injectable/injectable.dart';
import 'dep_638.dart';

class CalendarGroupsState extends Equatable {
  const CalendarGroupsState({
    this.groups = const <CalendarGroup>[],
    this.status = LoadingStatus.initial,
    this.failure,
  });

  final List<CalendarGroup> groups;
  final LoadingStatus status;
  final SomeFailure? failure;

  CalendarGroupsState copyWith({
    List<CalendarGroup>? groups,
    LoadingStatus? status,
    SomeFailure? Function()? failure,
  }) {
    return CalendarGroupsState(
      groups: groups ?? this.groups,
      status: status ?? this.status,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [groups, status, failure];
}

/// Registered as a factory ([injectable]): a **new** instance per [CalendarBlocProvider] mount so
/// calendar groups are not reused across account switches (no process-long singleton).
@injectable
class CalendarGroupsCubit extends SafeCubit<CalendarGroupsState> {
  CalendarGroupsCubit({required CalendarRepository calendarRepository})
      : _calendarRepository = calendarRepository,
        super(const CalendarGroupsState());

  final CalendarRepository _calendarRepository;

  Future<void> load() async {
    if (state.status == LoadingStatus.loading) return;
    emit(state.copyWith(status: LoadingStatus.loading, failure: () => null));
    final result = await _calendarRepository.listCalendarGroups();
    result.fold(
      (failure) => emit(
        state.copyWith(status: LoadingStatus.error, failure: () => failure),
      ),
      (groups) => emit(
        state.copyWith(
          groups: groups,
          status: LoadingStatus.loaded,
          failure: () => null,
        ),
      ),
    );
  }

  Future<void> createGroup({
    required String name,
    required String colorHex,
  }) async {
    final result = await _calendarRepository.createCalendarGroup(
      name: name,
      colorHex: colorHex,
    );
    result.fold(
      (failure) => emit(state.copyWith(failure: () => failure)),
      (_) => load(),
    );
  }

  void syncGroups(List<CalendarGroup> groups) {
    emit(state.copyWith(groups: groups));
  }

  Future<void> updateGroup({
    required String id,
    String? name,
    String? colorHex,
    int? sortOrder,
  }) async {
    final previousGroups = state.groups;
    final updatedGroups = state.groups.map((g) {
      if (g.id != id) return g;
      return g.copyWith(
        name: name ?? g.name,
        color: colorHex != null
            ? const ColorHexNonNullableConverter().fromJson(colorHex)
            : g.color,
        sortOrder: sortOrder ?? g.sortOrder,
      );
    }).toList();
    emit(state.copyWith(groups: updatedGroups));

    final result = await _calendarRepository.updateCalendarGroup(
      id: id,
      name: name,
      colorHex: colorHex,
      sortOrder: sortOrder,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(groups: previousGroups, failure: () => failure),
      ),
      (_) {},
    );
  }

  /// Removes all events and tasks in the calendar permanently. Returns `true` on success.
  Future<bool> deleteGroupWithContents(String id) async {
    final result = await _calendarRepository.deleteCalendarGroupWithContents(
      id: id,
    );
    return result.fold(
      (failure) async {
        emit(state.copyWith(failure: () => failure));
        return false;
      },
      (_) async {
        await load();
        return true;
      },
    );
  }
}
