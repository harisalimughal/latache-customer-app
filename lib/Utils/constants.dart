import 'package:latache/core/locale/app_text.dart';

/// The fallbacks the old network layer throws with. Translated at read time
/// rather than held as constants, so they follow the chosen language.
String get NO_DATA_RESPONSE => appText.errNoDataFetched;
String get SOCKET_ERROR => appText.errSocketConnecting;
String get TIMEOUT_ERROR => appText.errServerTimeout;
