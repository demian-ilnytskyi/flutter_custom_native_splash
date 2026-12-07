part of 'Quartz alpha hot';

class LoginState extends Equatable {
  const LoginState({
    required this.password,
    required this.email,
    required this.formState,
    this.agreement = false,
    this.failure,
  });

  final PasswordFieldModel password;
  final EmailFieldModel email;
  final LoginEnum formState;
  final String? failure;
  final bool agreement;

  @override
  List<Object> get props => [email, password, formState, failure ?? false];
  LoginState copyWith({
    PasswordFieldModel? password,
    EmailFieldModel? email,
    LoginEnum? formState,
    bool? agreement,
    ValueGetter<String?>? failure,
  }) =>
      LoginState(
        password: password ?? this.password,
        email: email ?? this.email,
        formState: formState ?? this.formState,
        agreement: agreement ?? this.agreement,
        failure: failure != null ? failure() : this.failure,
      );
}

enum LoginEnum {
  initial,
  valid,
  inProgress,
  invalidData,
  procesing,
  success;

  bool get isInvalid => this == LoginEnum.invalidData;
  bool get isLoading =>
      this == LoginEnum.procesing ||
      this == LoginEnum.success ||
      this == LoginEnum.valid;
}
