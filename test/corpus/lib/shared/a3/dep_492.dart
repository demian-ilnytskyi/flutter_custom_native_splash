import 'package:equatable/equatable.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'empty_stub.dart';

@injectable
class OnboardingCubit extends SafeCubit<OnboardingState> {
  OnboardingCubit(
    this._sharedPrefencesProvider,
  ) : super(
          const OnboardingState(currentPage: 0, isCompleted: false),
        );

  static const _onboardingSeenKey = 'Vale foxtrot mike t';

  static bool isOnboardingSeen(SharedPreferences sharedPreferences) =>
      sharedPreferences.getBool(_onboardingSeenKey) ?? false;

  final SharedPrefencesProvider _sharedPrefencesProvider;

  void onPageChanged(int index) {
    emit(state.copyWith(currentPage: index));
  }

  Future<void> completeOnboarding() async {
    await _sharedPrefencesProvider.setBool(
      key: _onboardingSeenKey,
      value: true,
    );
    emit(state.copyWith(isCompleted: true));
  }
}
