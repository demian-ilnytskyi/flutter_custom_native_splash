import 'dart:async';
import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:uuid/uuid.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class StickerOptionsBloc
    extends SafeBloc<StickerOptionsEvent, StickerOptionsState> {
  StickerOptionsBloc({
    required IDashboardRepository dashboardRepository,
    required IDataPickerRepository dataPickerRepository,
    required UserRepository userRepository,
  }) : _dashboardRepository = dashboardRepository,
       _dataPickerRepository = dataPickerRepository,
       _userRepository = userRepository,
       _lastLanguageCode =
           userRepository.currentUserSetting.language.languageCode,
       super(const StickerOptionsState()) {
    on<_Load>(
      _onLoad,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
    on<_SelectVariant>(_onSelectVariant);
    on<_ToggleExpanded>(_onToggleExpanded);
    on<_Search>(_onSearch);
    on<_QueueStickerForPlacement>(_onQueueStickerForPlacement);
    on<_ClearStickerQueuedForPlacement>(_onClearStickerQueuedForPlacement);
    on<_RecordStickerUsed>(_onRecordStickerUsed);
    on<_UploadStarted>(_onUploadStarted);
    on<_UploadPickImage>(_onUploadPickImage);
    on<_UploadRemoveBackgroundChanged>(_onUploadRemoveBackgroundChanged);
    on<_UploadComplete>(_onUploadComplete);
    on<_DeleteCustomSticker>(_onDeleteCustomSticker);
    on<_ResetUserStickerLists>(_onResetUserStickerLists);
    _userSettingSubscription = _userRepository.userSetting.listen(
      _onUserSettingChanged,
    );
    _lastUserId = _userRepository.currentUser.id;
    _userSubscription = _userRepository.user.listen(_onUserChanged);
    add(const StickerOptionsEvent.load());
  }

  final IDashboardRepository _dashboardRepository;
  final IDataPickerRepository _dataPickerRepository;
  final UserRepository _userRepository;
  late final StreamSubscription<UserSetting> _userSettingSubscription;
  late final StreamSubscription<User> _userSubscription;
  String _lastLanguageCode;
  late String _lastUserId;
  Timer? _searchDebounce;
  Completer<void>? _searchDebounceCompleter;

  void _onUserSettingChanged(UserSetting setting) {
    final code = setting.language.languageCode;
    if (code == _lastLanguageCode) return;
    _lastLanguageCode = code;
    add(StickerOptionsEvent.load(forceRefresh: true, languageCode: code));
  }

  void _onUserChanged(User user) {
    final userId = user.id;
    if (userId == _lastUserId) return;
    _lastUserId = userId;
    if (user.isEmpty) {
      add(const StickerOptionsEvent.resetUserStickerLists());
      return;
    }
    add(const StickerOptionsEvent.load(forceRefresh: true));
  }

  void _onResetUserStickerLists(
    _ResetUserStickerLists event,
    Emitter<StickerOptionsState> emit,
  ) {
    emit(
      state.copyWith(
        customStickers: const [],
        recentStickers: const [],
        stickerQueuedForPlacement: null,
        stickerQueuedForPlacementTileId: null,
        customStickerDeleteSyncToken: 0,
        customStickerDeleteStoragePath: null,
        customStickerDeleteAffectedSheetIds: const [],
      ),
    );
  }

  Future<void> _emitSectionsWithUserStickerRows(
    Emitter<StickerOptionsState> emit, {
    required List<DashboardStickerSection> sections,
    required bool isLoading,
    SomeFailure? failure,
  }) async {
    if (emit.isDone) return;
    final customResult = await _dashboardRepository
        .getDashboardCustomStickers();
    if (emit.isDone) return;
    final customStickers = customResult.fold(
      (_) => <DashboardSticker>[],
      (stickers) => stickers,
    );
    final recentsResult = await _dashboardRepository
        .getDashboardStickerRecents();
    if (emit.isDone) return;
    final recentStickers = recentsResult.fold(
      (_) => <DashboardSticker>[],
      (ids) => DashboardStickerUtils.stickersForOrderedIds(
        sections,
        ids,
        customStickers: customStickers,
      ),
    );
    emit(
      state.copyWith(
        sections: sections,
        isLoading: isLoading,
        failure: failure,
        recentStickers: recentStickers,
        customStickers: customStickers,
      ),
    );
  }

  Future<void> _refreshUserStickerRowsOnly(
    Emitter<StickerOptionsState> emit,
  ) async {
    if (emit.isDone) return;
    final userId = _userRepository.currentUser.id;
    if (userId.isEmpty) {
      emit(
        state.copyWith(
          customStickers: const <DashboardSticker>[],
          recentStickers: const <DashboardSticker>[],
        ),
      );
      return;
    }
    final customResult = await _dashboardRepository
        .getDashboardCustomStickers();
    if (emit.isDone) return;
    final customStickers = customResult.fold(
      (_) => userId == _lastUserId
          ? state.customStickers
          : const <DashboardSticker>[],
      (stickers) => stickers,
    );
    final recentsResult = await _dashboardRepository
        .getDashboardStickerRecents();
    if (emit.isDone) return;
    final recentStickers = recentsResult.fold(
      (_) => userId == _lastUserId
          ? state.recentStickers
          : const <DashboardSticker>[],
      (ids) => DashboardStickerUtils.stickersForOrderedIds(
        state.sections,
        ids,
        customStickers: customStickers,
      ),
    );
    emit(
      state.copyWith(
        recentStickers: recentStickers,
        customStickers: customStickers,
      ),
    );
  }

  Future<void> _onLoad(_Load event, Emitter<StickerOptionsState> emit) async {
    if (!event.forceRefresh && state.sections.isNotEmpty) {
      await _refreshUserStickerRowsOnly(emit);
      return;
    }

    final lang =
        event.languageCode ??
        _userRepository.currentUserSetting.language.languageCode;

    // Hydrate from the repository's in-memory cache synchronously so a
    // freshly-created bloc instance (e.g. after navigating back to the
    // dashboard) renders cached stickers immediately, without a loader flash.
    final cached = _dashboardRepository.cachedDashboardStickers(lang: lang);
    if (cached != null && cached.isNotEmpty) {
      await _emitSectionsWithUserStickerRows(
        emit,
        sections: cached,
        isLoading: false,
      );
      if (!event.forceRefresh) return;
    }

    if (state.sections.isEmpty) {
      emit(state.copyWith(isLoading: true, failure: null));
    }
    final result = await _dashboardRepository.getDefaultDashboardStickers(
      lang: lang,
      forceRefresh: event.forceRefresh,
    );
    if (emit.isDone) return;
    await result.fold(
      (failure) async {
        emit(state.copyWith(isLoading: false, failure: failure));
      },
      (sections) async {
        await _emitSectionsWithUserStickerRows(
          emit,
          sections: sections,
          isLoading: false,
        );
      },
    );
  }

  void _onSelectVariant(
    _SelectVariant event,
    Emitter<StickerOptionsState> emit,
  ) {
    if (state.selectedVariants[event.tileId]?.id == event.variant.id) return;
    emit(
      state.copyWith(
        selectedVariants: {
          ...state.selectedVariants,
          event.tileId: event.variant,
        },
      ),
    );
  }

  void _onToggleExpanded(
    _ToggleExpanded event,
    Emitter<StickerOptionsState> emit,
  ) {
    emit(state.copyWith(isExpanded: !state.isExpanded));
  }

  Future<void> _onSearch(
    _Search event,
    Emitter<StickerOptionsState> emit,
  ) async {
    _cancelSearchDebounce();

    if (event.query.isEmpty) {
      if (state.searchQuery.isNotEmpty) {
        emit(state.copyWith(searchQuery: ''));
      }
      return;
    }

    final completer = Completer<void>();
    _searchDebounceCompleter = completer;
    _searchDebounce = Timer(DashboardConstants.stickerSearchDebounce, () {
      if (!emit.isDone && !isClosed && state.searchQuery != event.query) {
        emit(state.copyWith(searchQuery: event.query));
      }
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    await completer.future;
  }

  void _onClearStickerQueuedForPlacement(
    _ClearStickerQueuedForPlacement event,
    Emitter<StickerOptionsState> emit,
  ) {
    if (state.stickerQueuedForPlacement == null &&
        state.stickerQueuedForPlacementTileId == null) {
      return;
    }
    emit(
      state.copyWith(
        stickerQueuedForPlacement: null,
        stickerQueuedForPlacementTileId: null,
      ),
    );
  }

  void _onQueueStickerForPlacement(
    _QueueStickerForPlacement event,
    Emitter<StickerOptionsState> emit,
  ) {
    emit(
      state.copyWith(
        stickerQueuedForPlacement: event.sticker,
        stickerQueuedForPlacementTileId: event.selectionTileId,
      ),
    );
  }

  Future<void> _onRecordStickerUsed(
    _RecordStickerUsed event,
    Emitter<StickerOptionsState> emit,
  ) async {
    final previous = state.recentStickers;
    final next = DashboardStickerUtils.pushRecentSticker(
      previous,
      event.sticker,
    );
    emit(state.copyWith(recentStickers: next));
    final result = await _dashboardRepository.syncDashboardStickerRecents(next);
    if (emit.isDone) return;
    result.fold((_) => emit(state.copyWith(recentStickers: previous)), (_) {});
  }

  void _safeCompleteSearchDebounceCompleter() {
    final completer = _searchDebounceCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  void _cancelSearchDebounce() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
    _safeCompleteSearchDebounceCompleter();
    _searchDebounceCompleter = null;
  }

  void _onUploadStarted(
    _UploadStarted event,
    Emitter<StickerOptionsState> emit,
  ) {
    emit(
      state.copyWith(
        uploadPhase: CustomStickerUploadPhase.pick,
        uploadPlatformUnsupported: false,
        uploadIsPickingImage: false,
        uploadIsProcessing: false,
        uploadRemoveBackground: false,
        uploadOriginalBytes: null,
        uploadProcessedBytes: null,
        uploadDisplayBytes: null,
        uploadFailure: null,
      ),
    );
    if (!_dashboardRepository.isCustomStickerBackgroundRemovalSupported) {
      emit(state.copyWith(uploadPlatformUnsupported: true));
    }
  }

  Future<void> _onUploadPickImage(
    _UploadPickImage event,
    Emitter<StickerOptionsState> emit,
  ) async {
    emit(state.copyWith(uploadIsPickingImage: true, uploadFailure: null));

    final picked = await _dataPickerRepository.pickImage(ImageSource.gallery);
    if (emit.isDone) return;

    if (picked == null) {
      emit(state.copyWith(uploadIsPickingImage: false));
      return;
    }

    final bytes = await DashboardStickerUtils.readFilePickerImageBytes(picked);
    if (emit.isDone) return;

    if (bytes == null) {
      emit(
        state.copyWith(
          uploadIsPickingImage: false,
          uploadFailure: SomeFailure.imageLoadError,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        uploadPhase: CustomStickerUploadPhase.edit,
        uploadOriginalBytes: bytes,
        uploadDisplayBytes: bytes,
        uploadRemoveBackground: false,
        uploadProcessedBytes: null,
        uploadIsPickingImage: false,
        uploadFailure: null,
      ),
    );
  }

  Future<void> _onUploadRemoveBackgroundChanged(
    _UploadRemoveBackgroundChanged event,
    Emitter<StickerOptionsState> emit,
  ) async {
    final originalBytes = state.uploadOriginalBytes;
    if (originalBytes == null) return;

    if (!event.enabled) {
      emit(
        state.copyWith(
          uploadRemoveBackground: false,
          uploadDisplayBytes: originalBytes,
          uploadFailure: null,
        ),
      );
      return;
    }

    final cached = state.uploadProcessedBytes;
    if (cached != null) {
      emit(
        state.copyWith(
          uploadRemoveBackground: true,
          uploadDisplayBytes: cached,
          uploadFailure: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        uploadRemoveBackground: true,
        uploadIsProcessing: true,
        uploadFailure: null,
      ),
    );

    final result = await _dashboardRepository.removeCustomStickerBackground(
      originalBytes,
    );

    if (emit.isDone) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          uploadRemoveBackground: true,
          uploadIsProcessing: false,
          uploadFailure: failure,
        ),
      ),
      (processed) => emit(
        state.copyWith(
          uploadRemoveBackground: true,
          uploadIsProcessing: false,
          uploadProcessedBytes: processed,
          uploadDisplayBytes: processed,
          uploadFailure: null,
        ),
      ),
    );
  }

  Future<void> _onUploadComplete(
    _UploadComplete event,
    Emitter<StickerOptionsState> emit,
  ) async {
    final bytes = state.uploadDisplayBytes;
    if (bytes == null) return;

    emit(state.copyWith(uploadIsProcessing: true, uploadFailure: null));

    final stickerId = const Uuid().v4();
    final result = await _dashboardRepository.uploadCustomSticker(
      stickerId: stickerId,
      bytes: bytes,
    );

    if (emit.isDone) return;

    await result.fold(
      (failure) async => emit(
        state.copyWith(uploadIsProcessing: false, uploadFailure: failure),
      ),
      (sticker) async {
        await _refreshUserStickerRowsOnly(emit);
        if (emit.isDone) return;

        emit(
          state.copyWith(
            uploadIsProcessing: false,
            uploadPhase: CustomStickerUploadPhase.pick,
            uploadOriginalBytes: null,
            uploadProcessedBytes: null,
            uploadDisplayBytes: null,
          ),
        );
      },
    );
  }

  Future<void> _onDeleteCustomSticker(
    _DeleteCustomSticker event,
    Emitter<StickerOptionsState> emit,
  ) async {
    final sticker = event.sticker;
    final result = await _dashboardRepository.deleteDashboardCustomSticker(
      stickerId: sticker.id,
    );
    if (emit.isDone) return;

    await result.fold(
      (_) async {},
      (deleteResult) async {
        final customTileId = DashboardStickerUtils.stickerBarTileIdCustom(
          sticker,
        );
        final clearedQueued =
            state.stickerQueuedForPlacement?.id == sticker.id &&
            state.stickerQueuedForPlacementTileId == customTileId;
        final updatedCustomStickers = state.customStickers
            .where((s) => s.id != sticker.id)
            .toList(growable: false);
        final updatedRecentStickers = state.recentStickers
            .where((s) => s.id != sticker.id)
            .toList(growable: false);

        emit(
          state.copyWith(
            customStickers: updatedCustomStickers,
            recentStickers: updatedRecentStickers,
            stickerQueuedForPlacement: clearedQueued
                ? null
                : state.stickerQueuedForPlacement,
            stickerQueuedForPlacementTileId: clearedQueued
                ? null
                : state.stickerQueuedForPlacementTileId,
            customStickerDeleteSyncToken:
                state.customStickerDeleteSyncToken + 1,
            customStickerDeleteStoragePath: sticker.storagePath,
            customStickerDeleteAffectedSheetIds:
                deleteResult.affectedSheetIds,
          ),
        );

        await _dashboardRepository.syncDashboardStickerRecents(
          updatedRecentStickers,
        );
        if (emit.isDone) return;
        await _refreshUserStickerRowsOnly(emit);
      },
    );
  }

  @override
  Future<void> close() {
    _cancelSearchDebounce();
    _userSettingSubscription.cancel();
    _userSubscription.cancel();
    return super.close();
  }
}
