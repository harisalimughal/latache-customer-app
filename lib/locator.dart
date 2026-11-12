import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:latache/Navigation/Navigation_service.dart';

GetIt locator = GetIt.instance;

/// The app's root navigator, for code that has no `BuildContext` under a
/// Navigator (the floating timer sits above it). Null before the first frame.
///
/// Read through here, where [NavigationService] is imported the way it is
/// registered: the same file imported under a different spelling is a different
/// type to GetIt, and the lookup fails.
NavigatorState? get rootNavigator => locator<NavigationService>().navigatorKey.currentState;

void setupLocator() {
  locator.registerLazySingleton(() => NavigationService());
}
