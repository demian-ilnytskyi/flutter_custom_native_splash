enum ProgressButtonStateEnum {
  loading,
  error,
  normal,
  frozen;

  bool get isFrozen => this == ProgressButtonStateEnum.frozen;
  bool get isLoading => this == ProgressButtonStateEnum.loading;
}
