import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

@injectable
class RemindNotificationCubit extends SafeCubit<void> {
  RemindNotificationCubit(this._settingsRepository) : super(null);

  final ISettingsRepository _settingsRepository;

  Future<void> remindIn5Min(NotificationModel notification) async {
    await _settingsRepository.remindIn5Min(notification);
  }
}
