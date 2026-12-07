import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

enum AdminPushFormEnum {
  initial,
  inProgress,
  invalidData,
  sending,
  success;

  bool get isInitial => this == AdminPushFormEnum.initial;
  bool get isInvalid => this == AdminPushFormEnum.invalidData;
  bool get isSending => this == AdminPushFormEnum.sending;
  bool get isSuccess => this == AdminPushFormEnum.success;
}

class NotificationAdminState extends Equatable {
  const NotificationAdminState({
    this.apps = const [],
    this.selectedApp,
    this.activeTabIndex = 0,
    // Itineraries
    this.itineraries = const [],
    this.itinerariesLoading = false,
    this.itinerariesPage = 1,
    this.itinerariesHasNext = false,
    // Users search
    this.users = const [],
    this.usersLoading = false,
    this.usersQuery = '',
    this.usersPage = 1,
    this.usersHasNext = false,
    // Send push form
    this.target = 'Alp',
    this.selectedItinerary,
    this.selectedUserEmails = const [],
    this.title = const AdminPushTitleFieldModel.pure(),
    this.body = const AdminPushBodyFieldModel.pure(),
    this.urgent = true,
    this.formState = AdminPushFormEnum.initial,
    this.sendError,
    // History
    this.pushes = const [],
    this.historyLoading = false,
    this.historyPage = 1,
    this.historyHasNext = false,
    this.filterApp,
    this.filterStatus,
    this.filterDateFrom,
    this.filterDateTo,
    this.isCancelling = false,
    this.cancellingUid,
    this.selectedPushDetail,
    this.detailLoading = false,
    this.detailError,
  });

  final List<AdminAppModel> apps;
  final AdminAppModel? selectedApp;
  final int activeTabIndex;

  // Itineraries
  final List<AdminItineraryModel> itineraries;
  final bool itinerariesLoading;
  final int itinerariesPage;
  final bool itinerariesHasNext;

  // Users search
  final List<AdminUserModel> users;
  final bool usersLoading;
  final String usersQuery;
  final int usersPage;
  final bool usersHasNext;

  // Send push
  final String target; // 'all' | 'itinerary' | 'user'
  final AdminItineraryModel? selectedItinerary;
  final List<String> selectedUserEmails;
  String? get selectedUserEmail => selectedUserEmails.firstOrNull;
  final AdminPushTitleFieldModel title;
  final AdminPushBodyFieldModel body;
  final bool urgent; // true = immediate, false = 08:00 / 20:00 queue
  final AdminPushFormEnum formState;
  bool get isSending => formState.isSending;
  bool get sendSuccess => formState.isSuccess;
  final String? sendError;

  // History
  final List<AdminPushModel> pushes;
  final bool historyLoading;
  final int historyPage;
  final bool historyHasNext;
  final String? filterApp;
  final String? filterStatus;
  final DateTime? filterDateFrom;
  final DateTime? filterDateTo;
  final bool isCancelling;
  final String? cancellingUid;
  final AdminPushDetailModel? selectedPushDetail;
  final bool detailLoading;
  final String? detailError;

  bool get canSendPush => !formState.isSending;

  NotificationAdminState copyWith({
    List<AdminAppModel>? apps,
    AdminAppModel? Function()? selectedApp,
    int? activeTabIndex,
    List<AdminItineraryModel>? itineraries,
    bool? itinerariesLoading,
    int? itinerariesPage,
    bool? itinerariesHasNext,
    List<AdminUserModel>? users,
    bool? usersLoading,
    String? usersQuery,
    int? usersPage,
    bool? usersHasNext,
    String? target,
    AdminItineraryModel? Function()? selectedItinerary,
    List<String>? selectedUserEmails,
    AdminPushTitleFieldModel? title,
    AdminPushBodyFieldModel? body,
    bool? urgent,
    AdminPushFormEnum? formState,
    String? Function()? sendError,
    List<AdminPushModel>? pushes,
    bool? historyLoading,
    int? historyPage,
    bool? historyHasNext,
    String? Function()? filterApp,
    String? Function()? filterStatus,
    DateTime? Function()? filterDateFrom,
    DateTime? Function()? filterDateTo,
    bool? isCancelling,
    String? Function()? cancellingUid,
    AdminPushDetailModel? Function()? selectedPushDetail,
    bool? detailLoading,
    String? Function()? detailError,
  }) =>
      NotificationAdminState(
        apps: apps ?? this.apps,
        selectedApp:
            selectedApp != null ? selectedApp() : this.selectedApp,
        activeTabIndex: activeTabIndex ?? this.activeTabIndex,
        itineraries: itineraries ?? this.itineraries,
        itinerariesLoading: itinerariesLoading ?? this.itinerariesLoading,
        itinerariesPage: itinerariesPage ?? this.itinerariesPage,
        itinerariesHasNext: itinerariesHasNext ?? this.itinerariesHasNext,
        users: users ?? this.users,
        usersLoading: usersLoading ?? this.usersLoading,
        usersQuery: usersQuery ?? this.usersQuery,
        usersPage: usersPage ?? this.usersPage,
        usersHasNext: usersHasNext ?? this.usersHasNext,
        target: target ?? this.target,
        selectedItinerary: selectedItinerary != null
            ? selectedItinerary()
            : this.selectedItinerary,
        selectedUserEmails: selectedUserEmails ?? this.selectedUserEmails,
        title: title ?? this.title,
        body: body ?? this.body,
        urgent: urgent ?? this.urgent,
        formState: formState ?? this.formState,
        sendError: sendError != null ? sendError() : this.sendError,
        pushes: pushes ?? this.pushes,
        historyLoading: historyLoading ?? this.historyLoading,
        historyPage: historyPage ?? this.historyPage,
        historyHasNext: historyHasNext ?? this.historyHasNext,
        filterApp: filterApp != null ? filterApp() : this.filterApp,
        filterStatus: filterStatus != null ? filterStatus() : this.filterStatus,
        filterDateFrom:
            filterDateFrom != null ? filterDateFrom() : this.filterDateFrom,
        filterDateTo:
            filterDateTo != null ? filterDateTo() : this.filterDateTo,
        isCancelling: isCancelling ?? this.isCancelling,
        cancellingUid:
            cancellingUid != null ? cancellingUid() : this.cancellingUid,
        selectedPushDetail: selectedPushDetail != null
            ? selectedPushDetail()
            : this.selectedPushDetail,
        detailLoading: detailLoading ?? this.detailLoading,
        detailError: detailError != null ? detailError() : this.detailError,
      );

  @override
  List<Object?> get props => [
        apps,
        selectedApp,
        activeTabIndex,
        itineraries,
        itinerariesLoading,
        itinerariesPage,
        itinerariesHasNext,
        users,
        usersLoading,
        usersQuery,
        usersPage,
        usersHasNext,
        target,
        selectedItinerary,
        selectedUserEmails,
        title,
        body,
        urgent,
        formState,
        sendError,
        pushes,
        historyLoading,
        historyPage,
        historyHasNext,
        filterApp,
        filterStatus,
        filterDateFrom,
        filterDateTo,
        isCancelling,
        cancellingUid,
        selectedPushDetail,
        detailLoading,
        detailError,
      ];
}

