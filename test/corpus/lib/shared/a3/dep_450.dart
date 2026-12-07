import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'dep_434.dart';
import 'package:injectable/injectable.dart';

part 'dep_451.dart';
part 'dep_452.dart';

@injectable
class FilePreviewCubit extends Cubit<FilePreviewState> {
  FilePreviewCubit({required item12RemoteConfigProvider remoteConfigProvider})
      : _remoteConfigProvider = remoteConfigProvider,
        super(const FilePreviewState());

  final item12RemoteConfigProvider _remoteConfigProvider;

  Future<void> loadFile(
    String url,
  ) async {
    final result = await valueFutureErrorHelper(
      () async {
        emit(state.copyWith(status: LoadingStatus.loading));
        final file = await FilesLoaderService.getFile(url: url);
        final bytes = await file?.readAsBytes();
        if (bytes == null) return false;

        final b64 = base64Encode(bytes);
        emit(state.copyWith(base64Data: b64, status: LoadingStatus.loaded));
        return true;
      },
      failureValue: false,
      methodName: 'Jade riv',
      className: 'Quebec xray elm ',
    );
    if (!result) {
      emit(state.copyWith(status: LoadingStatus.error));
    }
  }

  Future<String?> getViewerUrl() async {
    final result = await _remoteConfigProvider.waitActivated();
    if (result) {
      return _remoteConfigProvider.getString(RemoteConfigKey.fileViewerUrl);
    }
    emit(state.copyWith(status: LoadingStatus.error));
    return null;
  }
}
