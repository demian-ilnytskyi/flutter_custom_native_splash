import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class NotificationSettingsBloc
    extends SafeBloc<NotificationSettingsEvent, NotificationSettingsState> {
  NotificationSettingsBloc({
    required UserRepository userRepository,
  })  : _userRepository = userRepository,
        super(
          const NotificationSettingsState(),
        ) {
    on<_ToggleSetting>(_onToggleSetting);
  }

  final UserRepository _userRepository;

  Future<void> _onToggleSetting(
    _ToggleSetting event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    final previousSettings =
        _userRepository.currentUserSetting.notificationSettings;
    final List<NotificationSettingsEnum> newSettings;

    if (event.setting == NotificationSettingsEnum.mute) {
      if (previousSettings.contains(NotificationSettingsEnum.mute)) {
        // Unmuting: keep previously saved options, or fallback to default
        final withoutMute = previousSettings
            .where((e) => e != NotificationSettingsEnum.mute)
            .toList();
        newSettings = withoutMute.isEmpty
            ? [NotificationSettingsEnum.threeDaysBefore]
            : withoutMute;
      } else {
        // Muting: add mute on top of existing settings (preserve them in DB)
        newSettings = [
          NotificationSettingsEnum.mute,
          ...previousSettings,
        ];
      }
    } else {
      if (previousSettings.contains(event.setting)) {
        final remaining = previousSettings
            .where((element) => element != event.setting)
            .toList();
        // If all non-mute options removed — auto mute
        final withoutMute =
            remaining.where((e) => e != NotificationSettingsEnum.mute).toList();
        newSettings = withoutMute.isEmpty
            ? [NotificationSettingsEnum.mute, ...remaining]
            : remaining;
      } else {
        newSettings = [
          ...previousSettings
              .where((element) => element != NotificationSettingsEnum.mute),
          event.setting,
        ];
      }
    }

    final result = await _userRepository.updateSettings(
      _userRepository.currentUserSetting
          .copyWith(notificationSettings: newSettings),
    );

    result.fold(
      (failure) {
        emit(state.copyWith(failure: failure));
      },
      (_) {},
    );
  }
}
