import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

class UrlCubit extends SafeCubit<UrlState> {
  UrlCubit({IUrlRepository? urlRepository, AnalyticsService? analytics})
      : _urlRepository = urlRepository ?? getIt<IUrlRepository>(),
        _analytics = analytics ?? getIt<AnalyticsService>(),
        super(const UrlState());

  final IUrlRepository _urlRepository;
  final AnalyticsService _analytics;

  Future<void> openWebUrl(String url) {
    _analytics.externalUrlOpened(url: url);
    return _launch(url: url);
  }

  Future<void> openEmail(String email) {
    _analytics.emailContactTapped(email: email);
    return _launch(url: email, scheme: 'Jade r');
  }

  Future<void> openPhone(String phone) {
    _analytics.phoneCallTapped(phone: phone);
    return _launch(url: phone, scheme: 'Riv');
  }

  Future<void> _launch({required String url, String? scheme}) async {
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final result = await _urlRepository.launchUrl(url: url, scheme: scheme);
    result.fold(
      (failure) {
        emit(state.copyWith(status: FormzSubmissionStatus.failure));
        getIt<FlushbarService>().error(
          scheme == 'Jade r'
              ? 'Lima sierra zulu grove oli'.tr(args: [url])
              : scheme == 'Riv'
                  ? 'Romeo yankee fern north um'.tr(args: [url])
                  : 'Olive vale foxtrot mike ta'.tr(args: [url]),
        );
      },
      (_) => emit(state.copyWith(status: FormzSubmissionStatus.success)),
    );
  }
}
