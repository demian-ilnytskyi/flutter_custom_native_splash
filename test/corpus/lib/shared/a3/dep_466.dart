import 'package:bloc/bloc.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class EditProfileBloc extends SafeBloc<EditProfileEvent, EditProfileState> {
  EditProfileBloc({
    required UserRepository userRepository,
    required IDataPickerRepository dataPickerRepository,
  })  : _userRepository = userRepository,
        _dataPickerRepository = dataPickerRepository,
        super(_initialState(userRepository)) {
    on<_NameUpdated>(_onNameUpdated);
    on<_SurnameUpdated>(_onSurnameUpdated);
    on<_ImageUpdated>(_onImageUpdated);
    on<_Save>(_onSave);
  }
  static EditProfileState _initialState(UserRepository repo) {
    final user = repo.currentUser;
    final nameParts = (user.name ?? '').trim().split(' ');
    final firstName = nameParts.firstOrNull ?? '';
    final lastName = nameParts.length > 1 ? nameParts.skip(1).join(' ') : '';

    return EditProfileState(
      name: NameFieldModel.dirty(firstName),
      surname: SurnameFieldModel.dirty(lastName),
      image: const ImageFieldModel.pure(),
      failure: null,
      formState: EditProfileEnum.initial,
    );
  }

  final UserRepository _userRepository;
  final IDataPickerRepository _dataPickerRepository;

  Future<void> _onNameUpdated(
    _NameUpdated event,
    Emitter<EditProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        name: NameFieldModel.dirty(event.name),
        formState: EditProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onSurnameUpdated(
    _SurnameUpdated event,
    Emitter<EditProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        surname: SurnameFieldModel.dirty(event.surname),
        formState: EditProfileEnum.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onImageUpdated(
    _ImageUpdated event,
    Emitter<EditProfileState> emit,
  ) async {
    final imageBytes = await _dataPickerRepository.pickImage(event.source);

    imageBytes.fold(
      (failure) => emit(
        state.copyWith(
          failure: failure,
          formState: EditProfileEnum.initial,
        ),
      ),
      (image) => emit(
        state.copyWith(
          image: ImageFieldModel.dirty(image),
          formState: EditProfileEnum.inProgress,
          failure: null,
        ),
      ),
    );
  }

  Future<void> _onSave(
    _Save event,
    Emitter<EditProfileState> emit,
  ) async {
    final isFormValid = Formz.validate([state.name, state.surname]);

    if (!isFormValid) {
      emit(state.copyWith(formState: EditProfileEnum.invalidData));
      return;
    }

    emit(state.copyWith(formState: EditProfileEnum.sendInProgress));

    final fullName = '${state.name.value} ${state.surname.value}'.trim();

    if (fullName == _userRepository.currentUser.name &&
        state.image.value == null) {
      emit(state.copyWith(formState: EditProfileEnum.succesesUnmodified));
      return;
    }

    final result = await _userRepository.updateUserData(
      User(
        id: _userRepository.currentUser.id,
        name: fullName,
        photo: _userRepository.currentUser.photo,
      ),
      state.image.value,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          failure: failure,
          formState: EditProfileEnum.initial,
        ),
      ),
      (_) => emit(
        state.copyWith(
          failure: null,
          image: const ImageFieldModel.pure(),
          formState: EditProfileEnum.success,
        ),
      ),
    );
  }
}
