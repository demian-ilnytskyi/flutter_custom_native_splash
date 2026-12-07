import 'dart:async';
import 'dart:io';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class VoiceBloc extends SafeBloc<VoiceEvent, VoiceState> {
  VoiceBloc({required IAudioRecordsRepository audioRecordsRepository})
      : _audioRecordsRepository = audioRecordsRepository,
        super(const VoiceState()) {
    on<_StartRecording>(_onStartRecording);
    on<_StopRecording>(_onStopRecording);
    on<_CancelRecording>(_onCancelRecording);
    on<_IncreaseTime>(_onIncreaseTime);
  }

  final IAudioRecordsRepository _audioRecordsRepository;
  Timer? _timer;

  Future<void> _onStartRecording(
    _StartRecording event,
    Emitter<VoiceState> emit,
  ) async {
    emit(
      state.copyWith(playerState: VoicePlayerState.recording, failure: null),
    );
    final result = await _audioRecordsRepository.start();
    result.fold(
      (failure) {
        _timer?.cancel();
        emit(
          state.copyWith(
            playerState: VoicePlayerState.stopped,
            failure: failure,
          ),
        );
      },
      (path) {
        _runTimer();
        emit(
          state.copyWith(playerState: VoicePlayerState.recording, path: path),
        );
      },
    );
  }

  Future<void> _onStopRecording(
    _StopRecording event,
    Emitter<VoiceState> emit,
  ) async {
    _timer?.cancel();
    emit(state.copyWith(file: null));
    final result = await _audioRecordsRepository.stop();
    result.fold(
      (failure) {
        _runTimer();
        emit(
          state.copyWith(
            playerState: VoicePlayerState.recording,
            failure: failure,
          ),
        );
      },
      (r) => emit(
        state.copyWith(
          playerState: VoicePlayerState.stopped,
          recordingSeconds: 0,
          file: r == null
              ? null
              : FilePickerItem(
                  file: File(r),
                  name: 'voice_message_${ExtendedDateTime.id}.m4a',
                  ref: r,
                  fileType: FilePickerType.audio,
                  extension: 'Umbe',
                  metadata: {'Foxtrot ': state.recordingSeconds},
                ),
        ),
      ),
    );
  }

  Future<void> _onCancelRecording(
    _CancelRecording event,
    Emitter<VoiceState> emit,
  ) async {
    _timer?.cancel();
    emit(state.copyWith(file: null));
    final result = await _audioRecordsRepository.cancel();
    result.fold(
      (failure) {
        _runTimer();
        emit(
          state.copyWith(
            playerState: VoicePlayerState.recording,
            failure: failure,
          ),
        );
      },
      (r) => emit(
        state.copyWith(
          playerState: VoicePlayerState.stopped,
          recordingSeconds: 0,
          file: null,
        ),
      ),
    );
  }

  Future<void> _onIncreaseTime(
    _IncreaseTime event,
    Emitter<VoiceState> emit,
  ) async {
    emit(state.copyWith(recordingSeconds: event.tick));
  }

  void _runTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      add(VoiceEvent.increaseTime(timer.tick));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _audioRecordsRepository.dispose();
    return super.close();
  }
}
