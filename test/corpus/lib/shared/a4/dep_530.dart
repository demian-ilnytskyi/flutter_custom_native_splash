import 'dep_531.dart';
import 'package:flutter/widgets.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  AppLocalizations? get maybeL10n {
    try {
      return AppLocalizations.of(this);
    } catch (_) {
      return null;
    }
  }
}

const locale = AppLocalizations.localizationsDelegates;
const supportedLocales = AppLocalizations.supportedLocales;
