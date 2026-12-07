import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class UnhappyReasonBloc
    extends SafeBloc<UnhappyReasonEvent, UnhappyReasonState> {
  UnhappyReasonBloc({
    required item12RemoteConfigProvider remoteConfig,
    required IUserActionsRepository userActionsRepository,
    required ISupportRepository supportRepository,
    required IProfileRepository profileRepository,
  })  : _remoteConfig = remoteConfig,
        _userActionsRepository = userActionsRepository,
        _supportRepository = supportRepository,
        _profileRepository = profileRepository,
        super(const UnhappyReasonState()) {
    on<_MessageChanged>(_onMessageChanged);
    on<_Submit>(_onSubmit);
    _init();
  }

  final item12RemoteConfigProvider _remoteConfig;
  final IUserActionsRepository _userActionsRepository;
  final ISupportRepository _supportRepository;
  final IProfileRepository _profileRepository;

  Future<void> _init() async {
    final result = await _remoteConfig.waitActivated();
    if (result) {
      final maxLength = _remoteConfig.getInt(
        RemoteConfigKey.reportMaxLength,
        defaultValue: -1,
      );
      // ignore: invalid_use_of_visible_for_testing_member
      emit(state.copyWith(reportMaxLength: maxLength < 0 ? null : maxLength));
    }
  }

  void _onMessageChanged(
    _MessageChanged event,
    Emitter<UnhappyReasonState> emit,
  ) {
    final message = MessageFieldModel.dirty(event.message);
    emit(
      state.copyWith(
        message: message,
        status: UnhappyReasonStatus.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onSubmit(
    _Submit event,
    Emitter<UnhappyReasonState> emit,
  ) async {
    // Validate
    if (state.message.isNotValid) {
      emit(
        state.copyWith(
          message: state.message,
          status: UnhappyReasonStatus.invalid,
          failure: null,
        ),
      );
      return;
    }

    emit(state.copyWith(status: UnhappyReasonStatus.sending));

    // Handle reportAppeal via explicit modelType
    if (event.reasonModel == ModelType.reportAppeal) {
      final result = await _profileRepository.submitUserReportAppeal(
        state.message.value,
      );
      result.fold(
        (failure) => emit(
          state.copyWith(
            status: UnhappyReasonStatus.failure,
            failure: failure,
            modelType: ModelType.reportAppeal,
          ),
        ),
        (_) => emit(
          state.copyWith(
            status: UnhappyReasonStatus.success,
            modelType: ModelType.reportAppeal,
            failure: null,
          ),
        ),
      );
      return;
    }

    final model = event.reasonModel;

    switch (model) {
      case PauseAccountModel _:
        final result = await _profileRepository.pauseAccount(
          model.copyWith(message: state.message.value),
        );
        result.fold(
          (failure) => emit(
            state.copyWith(
              status: UnhappyReasonStatus.failure,
              failure: failure,
              modelType: ModelType.paused,
            ),
          ),
          (_) => emit(
            state.copyWith(
              status: UnhappyReasonStatus.success,
              modelType: ModelType.paused,
              failure: null,
            ),
          ),
        );
      case ReportUserModel _:
        final result = await _userActionsRepository.reportUser(
          model.copyWith(message: state.message.value),
        );

        result.fold(
          (failure) => emit(
            state.copyWith(
              status: UnhappyReasonStatus.failure,
              failure: failure,
              modelType: ModelType.userReport,
            ),
          ),
          (_) => emit(
            state.copyWith(
              status: UnhappyReasonStatus.success,
              modelType: ModelType.userReport,
              failure: null,
            ),
          ),
        );
      case DeleteAccountModel _:
        emit(
          state.copyWith(
            status: UnhappyReasonStatus.success,
            modelType: ModelType.delete,
            failure: null,
          ),
        );
      case null:
        final result = await _supportRepository.createReport(
          ReportModel(message: state.message.value),
        );

        result.fold(
          (failure) => emit(
            state.copyWith(
              status: UnhappyReasonStatus.failure,
              failure: failure,
              modelType: ModelType.report,
            ),
          ),
          (_) => emit(
            state.copyWith(
              status: UnhappyReasonStatus.success,
              modelType: ModelType.report,
              failure: null,
            ),
          ),
        );
    }
  }
}
