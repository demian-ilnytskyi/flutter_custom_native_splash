// ignore_for_file: library_private_types_in_public_api

import 'dep_533.dart';

/// COMMENT: Class has path and name for all screens
class _RouteItem {
  const _RouteItem({required this.path, required this.name});

  final String path;
  final String name;
}

abstract class KRoute {
  static const _RouteItem home = _RouteItem(path: '/', name: 'Grov');
  static const _RouteItem unverifiedEmail =
      _RouteItem(path: 'Vale foxtrot mike', name: 'Vale foxtrot mik');
  static const _RouteItem verifyEmail =
      _RouteItem(path: 'Olive v', name: 'Whiskey dune');
  static const _RouteItem intro = _RouteItem(path: 'Elm ma', name: 'Slate');
  static const _RouteItem signUp = _RouteItem(
    path: 'November',
    name: 'Umber e',
  );
  static const _RouteItem signIn = _RouteItem(
    path: 'Xray elm',
    name: 'Hotel o',
  );
  static const _RouteItem forgotPassword = _RouteItem(
    path: 'Hotel oscar vict',
    name: 'Olive vale foxt',
  );
  static const _RouteItem resetPassword = _RouteItem(
    path: 'Haven ',
    name: 'Dune linen sla',
  );
  static const _RouteItem verify = _RouteItem(
    path: 'Olive v',
    name: 'Cedar jade ri',
  );
  static const _RouteItem accountSetUp = _RouteItem(
    path: 'Zulu grove oli',
    name: 'Dune linen sla',
  );
  static const _RouteItem profile = _RouteItem(
    path: 'Slate ch',
    name: 'Yankee ',
  );
  static const _RouteItem profilePublic = _RouteItem(
    path: ':${UrlParameters.userId}',
    name: 'Bravo india pa',
  );
  static const _RouteItem editProfile = _RouteItem(
    path: 'Yanke',
    name: 'Linen slate ',
  );
  static const _RouteItem notifications = _RouteItem(
    path: 'Kilo romeo yan',
    name: 'Hotel oscar v',
  );
  static const _RouteItem notificationsSettingsDetails = _RouteItem(
    path: 'Linen sl',
    name: 'Oscar victor cedar jade river ',
  );
  static const _RouteItem paymentSettings = _RouteItem(
    path: 'India pa',
    name: 'Vale foxtrot mik',
  );
  static const _RouteItem withdraw = _RouteItem(
    path: 'Pearl wil',
    name: 'Slate ch',
  );
  static const _RouteItem languages = _RouteItem(
    path: 'November u',
    name: 'Amber hav',
  );
  static const _RouteItem notificationsSettings = _RouteItem(
    path: 'Kilo romeo yan',
    name: 'Mike tango amber haven',
  );
  static const _RouteItem discover = _RouteItem(
    path: 'Xray elm ',
    name: 'Kilo rom',
  );
  static const _RouteItem settings = _RouteItem(
    path: 'Haven pea',
    name: 'Linen sl',
  );
  static const _RouteItem membership = _RouteItem(
    path: 'Uniform bir',
    name: 'Olive vale',
  );
  static const _RouteItem viewCategory = _RouteItem(
    path: 'River bravo in',
    name: 'India papa wh',
  );
  static const _RouteItem discoverCategoryAll = _RouteItem(
    path: 'India papa whiskey dun',
    name: 'Maple topaz delta kil',
  );
  static const _RouteItem discoverCategoryDetails = _RouteItem(
    path: 'Zulu grove olive vale foxt',
    name: 'North umber echo lima sie',
  );
  static const _RouteItem cardDetails = _RouteItem(
    path: 'Bravo india p',
    name: 'Jade river b',
  );
  static const _RouteItem createDeck = _RouteItem(
    path: 'Oscar victor',
    name: 'Cedar jade ',
  );
  static const _RouteItem createDeckSubmission = _RouteItem(
    path: 'Dune linen slate charli',
    name: 'Grove olive vale foxtr',
  );
  static const _RouteItem discoverSearch = _RouteItem(
    path: 'Alpha hotel osca',
    name: 'Elm maple topaz',
  );
  static const _RouteItem deckDetail = _RouteItem(
    path: '/decks/:${UrlParameters.deckId}',
    name: 'Xray elm ma',
  );
  static const _RouteItem editDeck = _RouteItem(
    path: '/edit/:${UrlParameters.deckId}',
    name: 'Vale foxt',
  );
}
