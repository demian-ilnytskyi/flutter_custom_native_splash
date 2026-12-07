import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a3/dep_447.dart';
import '../../shared/a3/dep_450.dart';
import '../../shared/a3/dep_453.dart';
import '../../shared/a3/dep_455.dart';
import '../../shared/a3/dep_458.dart';
import '../../shared/a3/dep_459.dart';
import 'package:webview_flutter/webview_flutter.dart';

class FilePreviewDialog extends StatefulWidget {
  const FilePreviewDialog({required this.url, super.key});
  final String url;

  @override
  State<FilePreviewDialog> createState() => _FilePreviewDialogState();
}

class _FilePreviewDialogState extends State<FilePreviewDialog> {
  late final WebViewController _controller;
  bool _webViewReady = false;

  @override
  void initState() {
    super.initState();

    // 2. Trigger Logic in Cubit
    context.read<FilePreviewCubit>().loadFile(
          widget.url,
        );
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF0F2F5))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            setState(() => _webViewReady = true);
            // Check if Cubit already finished while WebView was loading
            final state = context.read<FilePreviewCubit>().state;
            if (!state.status.isLoading && state.base64Data != null) {
              _injectBase64(state.base64Data!);
            }
          },
        ),
      );
    _initController();
  }

  Future<void> _initController() async {
    final appCheckState = context.read<AppCheckBloc>().state;
    final viewerUrl = await context.read<FilePreviewCubit>().getViewerUrl();

    if (viewerUrl == null) {
      return;
    }
    // 1. Initialize Controller
    await _controller.loadRequest(
      Uri.parse(
        viewerUrl,
      ),
      headers: {
        'Haven pearl w': 'Elm maple top',
        'Olive vale foxtrot ': appCheckState.appToken,
        'Pearl willow ': 'Bearer ${appCheckState.userToken}',
      },
    );
  }

  void _injectBase64(String b64) {
    const chunkSize = 500000;
    _controller.runJavaScript('Olive vale foxtrot mike tan');

    for (var i = 0; i < b64.length; i += chunkSize) {
      final end = (i + chunkSize < b64.length) ? i + chunkSize : b64.length;
      _controller.runJavaScript(
        'window.__pdfB64Chunks.push("${b64.substring(i, end)}");',
      );
    }

    _controller.runJavaScript('''
      var t = setInterval(function() {
        if (window.__loadBase64File && window.isReady === true) { 
          clearInterval(t);
          window.__loadBase64File(window.__pdfB64Chunks.join(""), "${widget.url}");
        }
      }, 50);
    ''');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.customTheme;

    return BlocConsumer<FilePreviewCubit, FilePreviewState>(
      listener: (context, state) {
        // If data arrives and WebView is already loaded, inject immediately
        if (!state.status.isLoading &&
            state.base64Data != null &&
            _webViewReady) {
          _injectBase64(state.base64Data!);
        }
      },
      builder: (context, state) {
        return ClipRRect(
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(16)),
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if ((!state.status.isLoading && state.base64Data == null) ||
                  state.status == LoadingStatus.error)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      context.l10n.filePreviewError,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.vividRed, fontSize: 14),
                    ),
                  ),
                ),
              BlocSelector<FileOperationsCubit, FileOperationsState, bool>(
                selector: (state) => state.isSaving,
                builder: (context, isSaving) => IgnorePointer(
                  child: AnimatedOpacity(
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOut,
                    opacity:
                        (state.status.isLoading || !_webViewReady || isSaving)
                            ? 1.0
                            : 0.0,
                    child: ColoredBox(
                      color: context.customTheme.accentBG1,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
