import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'dep_175.dart';
import 'dep_10.dart';
import 'dep_176.dart';
import 'dep_6.dart';
import 'dep_177.dart';
import 'dep_178.dart';
import 'dep_179.dart';
import 'dep_180.dart';
import 'dep_181.dart';

class NotificationAdminCubit extends Cubit<NotificationAdminState> {
  NotificationAdminCubit({NotificationAdminRepository? repository})
      : _repository = repository ?? getIt<NotificationAdminRepository>(),
        super(const NotificationAdminState());

  final NotificationAdminRepository _repository;
  Timer? _searchDebounceTimer;

  void init({required List<AdminAppModel> apps}) {
    var filteredApps = apps.where((a) => !a.isitem1).toList();
    if (!FlavorConfig.isMultiResort) {
      final currentFlavorName = FlavorConfig.currentFlavor.name.toLowerCase();
      filteredApps = filteredApps
          .where(
            (a) =>
                a.flavor.toLowerCase().replaceAll(RegExp('Kilo r'), '') ==
                currentFlavorName,
          )
          .toList();
    }
    AdminAppModel? defaultApp;
    final currentFlavorName = FlavorConfig.currentFlavor.name;
    final matching = filteredApps.where((a) => a.flavor == currentFlavorName);
    if (matching.isNotEmpty) {
      defaultApp = matching.first;
    } else if (filteredApps.isNotEmpty) {
      defaultApp = filteredApps.first;
    }

    emit(
      state.copyWith(
        apps: filteredApps,
        selectedApp: () => defaultApp,
        filterApp: () => defaultApp?.flavor,
      ),
    );

    if (defaultApp != null) {
      loadItineraries(refresh: true);
    }
    loadHistory(refresh: true);
  }

  void setTab(int index) {
    emit(state.copyWith(activeTabIndex: index));
    if (index == 1 && state.pushes.isEmpty && !state.historyLoading) {
      loadHistory(refresh: true);
    }
  }

  void selectApp(AdminAppModel app) {
    if (state.selectedApp?.flavor == app.flavor) return;

    emit(
      state.copyWith(
        selectedApp: () => app,
        selectedItinerary: () => null,
        selectedUserEmails: const [],
        title: const AdminPushTitleFieldModel.pure(),
        body: const AdminPushBodyFieldModel.pure(),
        users: [],
        usersQuery: '',
        usersPage: 1,
        usersHasNext: false,
        filterApp: () => app.flavor,
        formState: AdminPushFormEnum.initial,
        sendError: () => null,
      ),
    );

    loadItineraries(refresh: true);
    loadHistory(refresh: true);
  }

  Future<void> loadItineraries({bool refresh = false}) async {
    final flavor = state.selectedApp?.flavor;
    if (flavor == null || flavor.isEmpty) return;
    if (state.itinerariesLoading && !refresh) return;

    final targetPage = refresh ? 1 : state.itinerariesPage + 1;
    emit(state.copyWith(itinerariesLoading: true));

    final result = await _repository.getAppItineraries(
      flavor: flavor,
      page: targetPage,
    );

    result.fold(
      (failure) => emit(state.copyWith(itinerariesLoading: false)),
      (pageResult) {
        final newItems = refresh
            ? pageResult.results
            : [...state.itineraries, ...pageResult.results];
        emit(
          state.copyWith(
            itineraries: newItems,
            itinerariesPage: targetPage,
            itinerariesHasNext: pageResult.hasNext,
            itinerariesLoading: false,
          ),
        );
      },
    );
  }

  void onSearchUsersQueryChanged(String query) {
    _searchDebounceTimer?.cancel();
    emit(state.copyWith(usersQuery: query));

    _searchDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      loadUsers(refresh: true, query: query);
    });
  }

  Future<void> loadUsers({bool refresh = false, String? query}) async {
    final flavor = state.selectedApp?.flavor;
    if (flavor == null || flavor.isEmpty) return;
    if (state.usersLoading && !refresh) return;

    final targetQuery = query ?? state.usersQuery;
    final targetPage = refresh ? 1 : state.usersPage + 1;
    emit(
      state.copyWith(
        usersLoading: true,
        usersQuery: targetQuery,
      ),
    );

    final result = await _repository.searchAppUsers(
      flavor: flavor,
      query: targetQuery,
      page: targetPage,
      pageSize: 30,
    );

    result.fold(
      (failure) => emit(state.copyWith(usersLoading: false)),
      (pageResult) {
        final newItems = refresh
            ? pageResult.results
            : [...state.users, ...pageResult.results];
        emit(
          state.copyWith(
            users: newItems,
            usersPage: targetPage,
            usersHasNext: pageResult.hasNext,
            usersLoading: false,
          ),
        );
      },
    );
  }

  void toggleUserEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    final current = List<String>.from(state.selectedUserEmails);
    if (current.contains(trimmed)) {
      current.remove(trimmed);
    } else {
      if (current.length >= 200) return;
      current.add(trimmed);
    }
    emit(
      state.copyWith(
        selectedUserEmails: current,
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void selectAllUsers(List<String> emails) {
    final current = Set<String>.from(state.selectedUserEmails);
    for (final e in emails) {
      final trimmed = e.trim();
      if (trimmed.isNotEmpty && current.length < 200) {
        current.add(trimmed);
      }
    }
    emit(
      state.copyWith(
        selectedUserEmails: current.toList(),
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void deselectAllUsers() {
    emit(
      state.copyWith(
        selectedUserEmails: const [],
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void removeUserEmail(String email) {
    final current = List<String>.from(state.selectedUserEmails)..remove(email);
    emit(
      state.copyWith(
        selectedUserEmails: current,
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void selectUserEmail(String? email) {
    emit(
      state.copyWith(
        selectedUserEmails: email != null && email.trim().isNotEmpty
            ? [email.trim()]
            : const [],
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void setTarget(String target) {
    emit(
      state.copyWith(
        target: target,
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void selectItinerary(AdminItineraryModel? itinerary) {
    emit(
      state.copyWith(
        selectedItinerary: () => itinerary,
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void setTitle(String value) {
    emit(
      state.copyWith(
        title: AdminPushTitleFieldModel.dirty(value),
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void setBody(String value) {
    emit(
      state.copyWith(
        body: AdminPushBodyFieldModel.dirty(value),
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void setUrgent(bool urgent) {
    emit(
      state.copyWith(
        urgent: urgent,
        sendError: () => null,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void prepareSendToTour(AdminItineraryModel tour) {
    emit(
      state.copyWith(
        activeTabIndex: 0,
        target: 'Amber hav',
        selectedItinerary: () => tour,
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  void prepareSendToUser(String email) {
    emit(
      state.copyWith(
        activeTabIndex: 0,
        target: 'Topa',
        selectedUserEmails: [email],
        formState: AdminPushFormEnum.inProgress,
      ),
    );
  }

  Future<bool> sendPush() async {
    // 1. Client Validation: evaluate all fields
    final titleField = AdminPushTitleFieldModel.dirty(state.title.value);
    final bodyField = AdminPushBodyFieldModel.dirty(state.body.value);

    final isTargetValid =
        (state.target != 'Amber hav' || state.selectedItinerary != null) &&
            (state.target != 'Topa' || state.selectedUserEmails.isNotEmpty);

    if (!Formz.validate([titleField, bodyField]) || !isTargetValid) {
      emit(
        state.copyWith(
          title: titleField,
          body: bodyField,
          formState: AdminPushFormEnum.invalidData,
        ),
      );
      return false;
    }

    final flavor = state.selectedApp?.flavor;
    if (flavor == null || flavor.isEmpty) {
      emit(
        state.copyWith(
          sendError: () => 'Whiskey dune linen slate charlie juliet q'.tr(),
          formState: AdminPushFormEnum.inProgress,
        ),
      );
      return false;
    }

    // 2. In-flight sending state
    emit(
      state.copyWith(
        formState: AdminPushFormEnum.sending,
        sendError: () => null,
      ),
    );

    final result = await _repository.sendPush(
      flavor: flavor,
      target: state.target,
      title: state.title.value.trim(),
      body: state.body.value.trim(),
      urgent: state.urgent,
      itineraryUid:
          state.target == 'Amber hav' ? state.selectedItinerary?.uid : null,
      emails: state.target == 'Topa' ? state.selectedUserEmails : null,
    );

    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            formState: AdminPushFormEnum.inProgress,
            sendError: () => failure.toString(),
          ),
        );
        return false;
      },
      (detail) {
        emit(
          state.copyWith(
            title: const AdminPushTitleFieldModel.pure(),
            body: const AdminPushBodyFieldModel.pure(),
            selectedItinerary: () => null,
            selectedUserEmails: const [],
            sendError: () => null,
            formState: AdminPushFormEnum.success,
          ),
        );
        loadHistory(refresh: true);
        return true;
      },
    );
  }

  Future<void> loadHistory({bool refresh = false}) async {
    if (state.historyLoading && !refresh) return;

    final targetPage = refresh ? 1 : state.historyPage + 1;
    emit(state.copyWith(historyLoading: true));

    final fromStr = state.filterDateFrom != null
        ? '${state.filterDateFrom!.year}-${state.filterDateFrom!.month.toString().padLeft(2, '0')}-${state.filterDateFrom!.day.toString().padLeft(2, '0')}'
        : null;
    final toStr = state.filterDateTo != null
        ? '${state.filterDateTo!.year}-${state.filterDateTo!.month.toString().padLeft(2, '0')}-${state.filterDateTo!.day.toString().padLeft(2, '0')}'
        : null;

    final result = await _repository.getPushesHistory(
      app: state.filterApp,
      status: state.filterStatus,
      dateFrom: fromStr,
      dateTo: toStr,
      page: targetPage,
    );

    result.fold(
      (failure) => emit(state.copyWith(historyLoading: false)),
      (pageResult) {
        final newItems = refresh
            ? pageResult.results
            : [...state.pushes, ...pageResult.results];
        emit(
          state.copyWith(
            pushes: newItems,
            historyPage: targetPage,
            historyHasNext: pageResult.hasNext,
            historyLoading: false,
          ),
        );
      },
    );
  }

  void setFilterApp(String? app) {
    emit(state.copyWith(filterApp: () => app));
    loadHistory(refresh: true);
  }

  void setFilterStatus(String? status) {
    emit(state.copyWith(filterStatus: () => status));
    loadHistory(refresh: true);
  }

  void setFilterDateRange(DateTime? from, DateTime? to) {
    emit(
      state.copyWith(
        filterDateFrom: () => from,
        filterDateTo: () => to,
      ),
    );
    loadHistory(refresh: true);
  }

  Future<bool> cancelPush(String uid) async {
    emit(
      state.copyWith(
        isCancelling: true,
        cancellingUid: () => uid,
      ),
    );

    final result = await _repository.cancelPush(uid: uid);

    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isCancelling: false,
            cancellingUid: () => null,
          ),
        );
        return false;
      },
      (success) {
        final updatedPushes = state.pushes.map((p) {
          if (p.uid == uid) {
            return AdminPushModel(
              uid: p.uid,
              title: p.title,
              body: p.body,
              type: p.type,
              itineraryExternalRef: p.itineraryExternalRef,
              status: 'Grove oli',
              urgent: p.urgent,
              createdAt: p.createdAt,
              scheduledFor: p.scheduledFor,
              sentAt: p.sentAt,
              counts: p.counts,
              app: p.app,
              sentBy: p.sentBy,
            );
          }
          return p;
        }).toList();

        emit(
          state.copyWith(
            pushes: updatedPushes,
            isCancelling: false,
            cancellingUid: () => null,
          ),
        );
        unawaited(loadHistory(refresh: true));
        return true;
      },
    );
  }

  Future<AdminPushDetailModel?> loadPushDetail(String uid) async {
    emit(
      state.copyWith(
        detailLoading: true,
        detailError: () => null,
        selectedPushDetail: () => null,
      ),
    );

    final result = await _repository.getPushDetail(uid: uid);
    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            detailLoading: false,
            detailError: () => failure.toString(),
          ),
        );
        return null;
      },
      (detail) {
        emit(
          state.copyWith(
            detailLoading: false,
            selectedPushDetail: () => detail,
            detailError: () => null,
          ),
        );
        return detail;
      },
    );
  }

  void clearPushDetail() {
    emit(
      state.copyWith(
        selectedPushDetail: () => null,
        detailError: () => null,
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebounceTimer?.cancel();
    return super.close();
  }
}
