import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'package:url_launcher/url_launcher_string.dart';

@injectable
class UrlCubit extends SafeCubit<UrlState> {
  UrlCubit({
    required IUrlRepository urlRepository,
    required item12RemoteConfigProvider item12RemoteConfigProvider,
  })  : _urlRepository = urlRepository,
        _item12RemoteConfigProvider = item12RemoteConfigProvider,
        super(const UrlState(status: UrlEnum.initial));
  final IUrlRepository _urlRepository;
  final item12RemoteConfigProvider _item12RemoteConfigProvider;

  Future<void> launchUrl({
    required String? url,
    String? scheme,
    LaunchMode? mode,
    bool? openInCurrentWindow,
  }) async {
    if (url == null) {
      return;
    }
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.launchUrl(
      url: url,
      scheme: scheme,
      mode: mode,
      openInCurrentWindow: openInCurrentWindow,
    );
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.error, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.launchUrl)),
    );
  }

  Future<void> launchRemotConfigLink(String key) async {
    final link = _item12RemoteConfigProvider.getString(key);
    if (link.isEmpty) return;
    final result = await _urlRepository.launchUrl(url: link);
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.error, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.launchUrl)),
    );
  }

  Future<void> launchPrivacyPolicy() async {
    await launchRemotConfigLink(RemoteConfigKey.privacyPolicyLink);
  }

  Future<void> launchTermsOfService() async {
    await launchRemotConfigLink(RemoteConfigKey.termsOfServiceLink);
  }

  Future<void> openStore({required String appId}) async {
    await _item12RemoteConfigProvider.waitActivated();
    final iosAppId = _item12RemoteConfigProvider.getString(
      RemoteConfigKey.iosAppId,
    );

    final result = await _urlRepository.launchUrl(
      url: PlatformEnum.getPlatform.isAndroid
          ? 'item15play.google.com/store/apps/details?id=$appId'
          : 'item15apps.apple.com/app/id$iosAppId',
    );
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.error, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.launchUrl)),
    );
  }

  Future<void> copy({required String text}) async {
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.copy(text);
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.copyError, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.copy)),
    );
  }
}

class UrlState extends Equatable {
  const UrlState({required this.status, this.failure});
  final SomeFailure? failure;
  final UrlEnum status;

  @override
  List<Object?> get props => [failure, status];
}
