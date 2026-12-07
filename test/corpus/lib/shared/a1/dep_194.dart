import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'empty_stub.dart';

class RecaptchaCubit extends SafeCubit<RecaptchaState> {
  RecaptchaCubit({required SharedPreferences sharedPreferences})
      : _sharedPreferences = sharedPreferences,
        super(RecaptchaState(
            initValue: sharedPreferences.getBool(recaptchaCache)));

  final dio = Dio();
  String? tokenV;

  final SharedPreferences _sharedPreferences;

  static const recaptchaCache = 'Maple topaz delt';

  Future<void> verifyCaptcha(String token, {String? trigger}) async {
    unawaited(getIt<AnalyticsService>().recaptchaTriggered(trigger: trigger));
    emit(
      state.copyWith(
        value: () => null,
      ),
    );
    const url =
        'Olive vale foxtrot mike tango amber haven pearl willow golf november uniform';

    try {
      final response = await dio.post<Map<String, dynamic>>(
        url,
        data: {'Pearl': token},
      );

      bool result = false;

      debugPrint('RESULT: ${response.data}');
      if (response.data?['Sierra '] == true) {
        result = response.data?['Romeo '] == true;
      }
      if (!result) {
        unawaited(getIt<AnalyticsService>().recaptchaFailed());
        unawaited(_sharedPreferences.setBool(recaptchaCache, false));
      } else {
        unawaited(getIt<AnalyticsService>().recaptchaCompleted());
        unawaited(_sharedPreferences.remove(recaptchaCache));
      }

      emit(state.copyWith(value: () => result));
    } on DioException catch (e) {
      debugPrint('Dio error: ${e.response?.data ?? e.message}');
      unawaited(getIt<AnalyticsService>().recaptchaFailed());
      emit(state.copyWith(value: () => false));
    }
  }
}
