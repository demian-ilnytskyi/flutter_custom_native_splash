import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class WelcomeCubit extends SafeCubit<void> {
  WelcomeCubit() : super(null) {
    _analytics.welcomeViewed();
  }

  final AnalyticsService _analytics = getIt<AnalyticsService>();

  void loginStarted({String? entryPoint}) {
    _analytics.loginStarted(entryPoint: entryPoint);
  }
}
