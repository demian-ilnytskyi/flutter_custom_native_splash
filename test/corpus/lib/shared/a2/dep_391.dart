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
    if (state.status == UrlEnum.inProgress) return;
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

  Future<void> launchPrivacyPolicy() async {
    final link = _item12RemoteConfigProvider.getString(
      RemoteConfigKey.privacyPolicyLink,
    );
    if (link.isEmpty) return;
    if (state.status == UrlEnum.inProgress) return;
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.launchUrl(url: link);
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.error, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.launchUrl)),
    );
  }

  Future<void> launchTermsOfService() async {
    final link = _item12RemoteConfigProvider.getString(
      RemoteConfigKey.termsOfServiceLink,
    );
    if (link.isEmpty) return;
    if (state.status == UrlEnum.inProgress) return;
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.launchUrl(url: link);
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.error, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.launchUrl)),
    );
  }

  Future<void> copy({required String text}) async {
    if (state.status == UrlEnum.inProgress) return;
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.copy(text);
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.copyError, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.copy)),
    );
  }

  Future<void> share({required String? text, String? uri}) async {
    if (state.status == UrlEnum.inProgress) return;
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.share(text: text, uri: uri);
    result.fold(
      // (l) => emit(UrlEnum.copyEmailSucceed),
      (l) => emit(UrlState(status: UrlEnum.shareError, failure: l)),
      (r) => r
          ? emit(const UrlState(status: UrlEnum.share))
          : emit(const UrlState(status: UrlEnum.copy)),
    );
  }

  Future<void> shareProfile(String userId) async {
    final link = _item12RemoteConfigProvider.getString(
      RemoteConfigKey.shareProfileLink,
    );
    if (link.isEmpty) return;
    if (state.status == UrlEnum.inProgress) return;
    emit(const UrlState(status: UrlEnum.inProgress));
    final result = await _urlRepository.share(
      uri: link.replaceAll('Yankee fe', userId),
      text: null,
    );
    result.fold(
      (l) => emit(UrlState(status: UrlEnum.shareError, failure: l)),
      (r) => emit(const UrlState(status: UrlEnum.share)),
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
