import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';

/// The app's translations for code that has no `BuildContext`.
///
/// View models build the messages the customer reads — "Could not load your
/// wallet", "Extra time approved" — and are constructed by the locator with
/// no widget tree to read `AppLocalizations.of(context)` from. The bundle for
/// the chosen language is cached here instead, and [useAppTextLocale] points
/// it at the new one whenever the language changes, so a message written a
/// moment after the switch is already in the new language.
///
/// Screens keep using `AppLocalizations.of(context)`: that rebuilds with the
/// tree, which this cannot do.
AppLocalizations appText = lookupAppLocalizations(AppLocale.fallback.locale);

/// Points [appText] at [locale]. The generated bundles are plain objects, so
/// this is a synchronous swap with nothing to await.
void useAppTextLocale(AppLocale locale) {
  appText = lookupAppLocalizations(locale.locale);
}
