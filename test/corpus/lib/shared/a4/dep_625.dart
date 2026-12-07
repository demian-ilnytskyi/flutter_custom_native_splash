import 'empty_stub.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ProfileBloc extends SafeBloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required UserRepository userRepository,
    required IDataPickerRepository dataPickerRepository,
  })  : _userRepository = userRepository,
        _dataPickerRepository = dataPickerRepository,
        super(
          const ProfileState(
            name: NameFieldModel.pure(),
            surname: SurnameFieldModel.pure(),
            image: ImageFieldModel.pure(),
            autobiography: AutobiographyFieldModel.pure(),
            failure: null,
            formState: ProfileEnum.initial,
            username: UserNameFieldModel.dirty(),
          ),
        ) {
    on<_NameUpdated>(_onNameUpdated);
    on<_SurnameUpdated>(_onSurnameUpdated);
    on<_ImageUpdated>(_onImageUpdated);
    on<_AutobiographyUpdated>(_onAutobiographyUpdated);
    on<_Save>(_onSave);
    on<_UsernameUpdated>(_onUsernameUpdated);
    _init();
  }

  final UserRepository _userRepository;
  final IDataPickerRepository _dataPickerRepository;
  bool imageLoading = false;

  Future<void> _init() async {
    final userSettings = _userRepository.currentUserSetting;
    final nameFieldModel = NameFieldModel.dirty(
      userSettings.firstName ?? '',
    );
    final surnameFieldModel = SurnameFieldModel.dirty(
      userSettings.lastName ?? '',
    );
    final autobiographyFieldModel = AutobiographyFieldModel.dirty(
      userSettings.autobiography ?? '',
    );
    // ignore: invalid_use_of_visible_for_testing_member
    emit(
      ProfileState(
        name: nameFieldModel,
        surname: surnameFieldModel,
        image: const ImageFieldModel.pure(),
        autobiography: autobiographyFieldModel,
        failure: null,
        formState: ProfileEnum.initial,
        username: UserNameFieldModel.dirty(
          _userRepository.currentUser.name ?? '',
        ),
      ),
    );
  }

  Future<void> _onNameUpdated(
    _NameUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    final nameFieldModel = NameFieldModel.dirty(event.name);
    emit(
      state.copyWith(
        name: nameFieldModel,
        formState: ProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onSurnameUpdated(
    _SurnameUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    final surnameFieldModel = SurnameFieldModel.dirty(event.surname);
    emit(
      state.copyWith(
        surname: surnameFieldModel,
        formState: ProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onUsernameUpdated(
    _UsernameUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    final usernameFieldModel = UserNameFieldModel.dirty(event.username);
    emit(
      state.copyWith(
        username: usernameFieldModel,
        formState: ProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onImageUpdated(
    _ImageUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    if (imageLoading) return;
    imageLoading = true;
    final imageBytes =
        await _dataPickerRepository.pickImage(ImageSource.gallery);
    imageLoading = false;
    if (imageBytes == null || imageBytes.bytes.isEmpty) return;
    final imageFieldModel = ImageFieldModel.dirty(
      imageBytes,
    );

    emit(
      state.copyWith(
        image: imageFieldModel,
        formState: ProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onAutobiographyUpdated(
    _AutobiographyUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        autobiography: AutobiographyFieldModel.dirty(event.autobiography),
        formState: ProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onSave(
    _Save event,
    Emitter<ProfileState> emit,
  ) async {
    if (Formz.validate(
      [
        state.name,
        state.surname,
        state.autobiography,
        state.username,
      ],
    )) {
      emit(state.copyWith(formState: ProfileEnum.sendInProgress));

      if (state.name.value == _userRepository.currentUserSetting.firstName &&
          state.surname.value == _userRepository.currentUserSetting.lastName &&
          state.autobiography.value ==
              _userRepository.currentUserSetting.autobiography &&
          state.image.value == null &&
          _userRepository.currentUser.name == state.username.value) {
        emit(
          state.copyWith(
            formState: ProfileEnum.succesesUnmodified,
          ),
        );
        return;
      }

      final result = await _userRepository.updateUserData(
        autobiography: state.autobiography.value,
        firstName: state.name.value,
        lastName: state.surname.value,
        image: state.image.value,
        username: state.username.value,
      );

      result.fold(
        (l) => emit(
          state.copyWith(
            failure: l,
            formState: ProfileEnum.initial,
          ),
        ),
        (r) => emit(
          state.copyWith(
            failure: null,
            image: const ImageFieldModel.pure(),
            formState: ProfileEnum.success,
          ),
        ),
      );
    } else {
      emit(state.copyWith(formState: ProfileEnum.invalidData));
    }
  }
}
