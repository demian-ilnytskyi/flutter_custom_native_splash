import 'dart:async';

import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class FlushbarCubit extends SafeCubit<FlushbarState> {
  FlushbarCubit({FlushbarService? flushbarService})
      : _flushbarService = flushbarService ?? getIt<FlushbarService>(),
        super(const FlushbarState()) {
    emit(_flushbarService.current);
    _subscription = _flushbarService.stream.listen(emit);
  }

  final FlushbarService _flushbarService;
  late final StreamSubscription<FlushbarState> _subscription;

  void success(String message) => _flushbarService.success(message);

  void error(String message) => _flushbarService.error(message);

  void info(
    String message, {
    String? buttonText,
    void Function()? buttonOnPressed,
  }) =>
      _flushbarService.info(message,
          buttonText: buttonText, buttonOnPressed: buttonOnPressed);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
