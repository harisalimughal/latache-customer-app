import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// Drives the dashboard shell: which tab is selected. Per-tab data lives in
/// that tab's own view model (the Home tab uses `HomeScreenViewModel`).
class HomeViewModel extends ChangeNotifier {
  late DashboardView _dashboardView;

  void init({required DashboardView dashboardView}) {
    dashboardView.setViewModel(this);
    _dashboardView = dashboardView;
  }

  DashboardView get dashboardView => _dashboardView;

  /// Owned here (not by the screen) so any tab can switch tabs through the
  /// view model without reaching for the dashboard's state.
  final PersistentTabController tabController = PersistentTabController();

  int _tabIndex = 0;
  int get tabIndex => _tabIndex;

  /// Called by [PersistentTabView.onTabChanged]. The controller is the source
  /// of truth for the visible tab; this keeps the rest of the app in sync.
  void setTabIndex(int index) {
    if (index == _tabIndex) return;
    _tabIndex = index;
    notifyListeners();
  }

  /// Switches tab programmatically, e.g. a Home shortcut opening Tasks.
  void goToTab(int index) => tabController.jumpToTab(index);

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }
}
