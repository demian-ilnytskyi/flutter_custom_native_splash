import 'dart:async';

import 'package:flutter/material.dart';
import 'empty_stub.dart';

class FlushbarService {
  final _controller = StreamController<FlushbarState>.broadcast();
  FlushbarState _current = const FlushbarState();

  Stream<FlushbarState> get stream => _controller.stream;
  FlushbarState get current => _current;

  void success(String message) {
    _emit(_current.copyWith(type: FlushbarType.success, message: message));
  }

  void error(String message) {
    _emit(_current.copyWith(type: FlushbarType.error, message: message));
  }

  void info(
    String message, {
    String? buttonText,
    void Function()? buttonOnPressed,
  }) {
    _emit(
      FlushbarState(
        newFlushBarKey: GlobalKey(),
        oldFlushBarKey: _current.newFlushBarKey,
        type: FlushbarType.info,
        message: message,
        buttonText: buttonText,
        buttonOnPressed: buttonOnPressed,
      ),
    );
  }

  void _emit(FlushbarState state) {
    _current = state;
    _controller.add(state);
  }

  void dispose() {
    _controller.close();
  }
}
