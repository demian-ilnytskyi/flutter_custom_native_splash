import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ContactUsBloc extends SafeBloc<ContactUsEvent, ContactUsState> {
  ContactUsBloc({
    required item12RemoteConfigProvider remoteConfig,
    required ISupportRepository supportRepository,
    required UserRepository userRepository,
  })  : _remoteConfig = remoteConfig,
        _supportRepository = supportRepository,
        _userRepository = userRepository,
        super(const ContactUsState()) {
    on<_MessageChanged>(_onMessageChanged);
    on<_Submit>(_onSubmit);
    _init();
  }

  final item12RemoteConfigProvider _remoteConfig;
  final UserRepository _userRepository;
  final ISupportRepository _supportRepository;

  Future<void> _init() async {
    final result = await _remoteConfig.waitActivated();
    if (result) {
      final maxLength = _remoteConfig.getInt(
        RemoteConfigKey.contactMaxLength,
        defaultValue: -1,
      );
      // ignore: invalid_use_of_visible_for_testing_member
      emit(state.copyWith(reportMaxLength: maxLength < 0 ? null : maxLength));
    }
  }

  void _onMessageChanged(_MessageChanged event, Emitter<ContactUsState> emit) {
    final message = MessageFieldModel.dirty(event.message);
    emit(state.copyWith(message: message, status: ContactUsStatus.inProgress));
  }

  Future<void> _onSubmit(_Submit event, Emitter<ContactUsState> emit) async {
    final message = MessageFieldModel.dirty(state.message.value);

    // Validate
    if (message.isNotValid) {
      emit(state.copyWith(message: message, status: ContactUsStatus.invalid));
      return;
    }

    emit(state.copyWith(status: ContactUsStatus.sending));

    final result = await _supportRepository.sendContactUs(
      ContactMessageModel(
        message: message.value,
        email: _userRepository.currentUser.email,
        phoneNumber: _userRepository.currentUser.phoneNumber,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: ContactUsStatus.failure, failure: failure),
      ),
      (_) => emit(state.copyWith(status: ContactUsStatus.success)),
    );
  }
}
