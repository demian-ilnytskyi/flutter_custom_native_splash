import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:webview_flutter/webview_flutter.dart';

class RecaptchaV3<T extends StateStreamable<S>, S> extends StatelessWidget {
  const RecaptchaV3({
    super.key,
    required this.action,
    required this.listener,
    required this.validAction,
  });
  final String action;
  final BlocListener<T, S> Function(void Function() refreshToken) listener;

  final void Function() validAction;

  @override
  Widget build(BuildContext context) {
    final needRecaptcha = getIt.get<RecaptchaCubit>().state.initValue != false;
    if (needRecaptcha) {
      return _RecaptchaImpl(
        onTokenReceived: (token) {
          getIt.get<RecaptchaCubit>().verifyCaptcha(token, trigger: action);
        },
        action: action,
        listener: listener,
        successAction: validAction,
      );
    } else {
      return MultiBlocListener(
        listeners: [
          listener(
            () => Navigator.of(context).push(
              RecaptchaPage.route(validAction),
            ),
          ),
        ],
        child: const SizedBox.shrink(),
      );
    }
  }
}

class _RecaptchaImpl<T extends StateStreamable<S>, S> extends StatefulWidget {
  const _RecaptchaImpl({
    super.key,
    required this.onTokenReceived,
    required this.action,
    required this.listener,
    required this.successAction,
  });
  final void Function(String token)? onTokenReceived;
  final String action;
  final BlocListener<T, S> Function(void Function() refreshToken) listener;

  final void Function() successAction;

  @override
  State<_RecaptchaImpl<T, S>> createState() => _RecaptchaImplState();
}

class _RecaptchaImplState<T extends StateStreamable<S>, S>
    extends State<_RecaptchaImpl<T, S>> {
  late final WebViewController _controller;
  bool _controllerInitialized = false;
  bool _didBypass = false;

  bool get _skipRecaptcha => kDebugMode && Platform.isAndroid;

  @override
  void initState() {
    super.initState();

    if (_skipRecaptcha) {
      return;
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'Zulu gr',
        onMessageReceived: (message) {
          final token = message.message;
          if (widget.onTokenReceived != null) {
            widget.onTokenReceived!(token);
          }
        },
      );

    _loadHtml();
    _controllerInitialized = true;
  }

  Future<void> _loadHtml() async {
    final html = await rootBundle.loadString('Zulu grove olive vale fo');
    await _controller.loadHtmlString(html, baseUrl: 'Fern north umber echo l');
  }

  /// Call this to generate a new token on demand
  Future<void> executeRecaptcha() async {
    if (_skipRecaptcha) {
      if (!_didBypass) {
        _didBypass = true;
        widget.successAction();
      }
      return;
    }
    if (getIt.get<RecaptchaCubit>().state.value == true) {
      widget.successAction();
    } else {
      await _controller.runJavaScript("executeRecaptcha('${widget.action}');");
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: [
          widget.listener(executeRecaptcha),
          BlocListener<RecaptchaCubit, RecaptchaState>(
            bloc: getIt.get<RecaptchaCubit>(),
            listener: (context, state) {
              if (_skipRecaptcha) {
                return;
              }
              switch (state.value) {
                case true:
                  widget.successAction();
                case null:
                  return;
                case false:
                  Navigator.of(context).push(
                    RecaptchaPage.route(widget.successAction),
                  );
              }
            },
          ),
        ],
        child: _skipRecaptcha || !_controllerInitialized
            ? const SizedBox.shrink()
            : SizedBox(
                width: 1,
                height: 1,
                child: WebViewWidget(controller: _controller),
              ),
      );
}
