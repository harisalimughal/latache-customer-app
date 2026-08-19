import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/core/shared_prefs.dart';

/// Backs the Home tab: greeting, wallet balance, service categories and the
/// featured tasker list.
///
/// The lists are seeded locally for now. When the endpoints land, swap the
/// bodies of [_fetchCategories] / [_fetchTaskers] for API calls — the view
/// does not need to change.
class HomeScreenViewModel extends ChangeNotifier {
  late HomeScreenView _homeScreenView;
  final SharedPrefs _sharedPrefs = SharedPrefs();

  void init({required HomeScreenView homeScreenView}) {
    homeScreenView.setViewModel(this);
    _homeScreenView = homeScreenView;
    // `init` runs from the view's `initState`, so the first `notifyListeners`
    // would land mid-build. Deferring to after the frame keeps the loading
    // state honest without marking the provider dirty while it is building.
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  bool _loading = true;
  bool get loading => _loading;

  void setLoading(bool loading) {
    _loading = loading;
    notifyListeners();
  }

  String _userName = '';
  String get userName => _userName;

  double _balance = 0;
  double get balance => _balance;

  List<ServiceCategory> _categories = const [];
  List<Tasker> _taskers = const [];

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// Both lists are filtered by the same search field, so typing "elec"
  /// narrows the grid and the tasker list together.
  List<ServiceCategory> get categories {
    if (_searchQuery.isEmpty) return _categories;
    return _categories
        .where((c) => c.label.toLowerCase().contains(_searchQuery))
        .toList();
  }

  List<Tasker> get taskers {
    if (_searchQuery.isEmpty) return _taskers;
    return _taskers
        .where(
          (t) =>
              t.name.toLowerCase().contains(_searchQuery) ||
              t.profession.toLowerCase().contains(_searchQuery),
        )
        .toList();
  }

  bool get hasResults => categories.isNotEmpty || taskers.isNotEmpty;

  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  Future<void> load() async {
    try {
      setLoading(true);
      _userName = await _greetingName();
      _balance = await _fetchBalance();
      _categories = await _fetchCategories();
      _taskers = await _fetchTaskers();
    } catch (e) {
      log(e.toString(), name: 'load | catch | HomeScreenViewModel');
      _homeScreenView.showError('Could not load your dashboard');
    } finally {
      setLoading(false);
    }
  }

  /// The greeting is cosmetic, so a storage hiccup falls back to a neutral
  /// name instead of taking the whole screen down with it.
  Future<String> _greetingName() async {
    try {
      // Bounded so a stalled storage read cannot hold the screen in its
      // loading state indefinitely.
      final Object? stored = await _sharedPrefs.getSignInName().timeout(
        const Duration(seconds: 5),
      );
      final String name = (stored ?? '').toString();
      return name.isEmpty ? 'there' : name;
    } catch (e) {
      log(e.toString(), name: '_greetingName | catch');
      return 'there';
    }
  }

  /// Pull-to-refresh on the Home tab.
  Future<void> refresh() => load();

  Future<double> _fetchBalance() async => 1245.50;

  Future<List<ServiceCategory>> _fetchCategories() async => const [
    ServiceCategory(
      id: 'electrician',
      label: 'Electrician',
      icon: Icons.bolt_rounded,
    ),
    ServiceCategory(
      id: 'plumbing',
      label: 'Plumbing',
      icon: Icons.plumbing_rounded,
    ),
    ServiceCategory(
      id: 'painter',
      label: 'Painter',
      icon: Icons.format_paint_rounded,
    ),
    ServiceCategory(
      id: 'carpentry',
      label: 'Carpentry',
      icon: Icons.handyman_rounded,
    ),
    ServiceCategory(
      id: 'moving',
      label: 'Moving Help',
      icon: Icons.local_shipping_outlined,
    ),
    ServiceCategory(
      id: 'gardening',
      label: 'Gardening',
      icon: Icons.park_outlined,
    ),
    ServiceCategory(
      id: 'general_repair',
      label: 'General Repair',
      icon: Icons.home_repair_service_outlined,
    ),
    ServiceCategory(
      id: 'cleaning',
      label: 'Cleaning',
      icon: Icons.auto_awesome_outlined,
    ),
    ServiceCategory(
      id: 'handyman',
      label: 'Handyman',
      icon: Icons.description_outlined,
    ),
  ];

  Future<List<Tasker>> _fetchTaskers() async => const [
    Tasker(
      id: '1',
      name: 'Marcus Jensen',
      profession: 'Electrician',
      photoUrl: 'https://i.pravatar.cc/150?img=12',
      rating: 4.9,
      jobsDone: 234,
      distanceKm: 2.3,
      hourlyRate: 45,
      isElite: true,
    ),
    Tasker(
      id: '2',
      name: 'Daniel Rivera',
      profession: 'Plumbing',
      photoUrl: 'https://i.pravatar.cc/150?img=33',
      rating: 4.8,
      jobsDone: 187,
      distanceKm: 3.1,
      hourlyRate: 38,
      isElite: true,
    ),
    Tasker(
      id: '3',
      name: 'Omar Haddad',
      profession: 'Painter',
      photoUrl: 'https://i.pravatar.cc/150?img=15',
      rating: 4.7,
      jobsDone: 142,
      distanceKm: 1.8,
      hourlyRate: 32,
    ),
  ];
}
