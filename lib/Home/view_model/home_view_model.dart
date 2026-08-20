import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_review.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// The sort/filter chips above the category results.
enum TaskerFilter { nearest, topRated, eliteOnly }

extension TaskerFilterX on TaskerFilter {
  String get label => switch (this) {
    TaskerFilter.nearest => 'Nearest',
    TaskerFilter.topRated => 'Top Rated',
    TaskerFilter.eliteOnly => 'Elite Only',
  };
}

/// The one view model behind the Home side of the app: the dashboard shell,
/// the Home tab, the app-wide service location, a category's tasker results
/// and the tasker profile all read from and write to this.
///
/// Only flows whose state must die with their screen get their own view model
/// (the booking transaction, the location picker sheet and the chat sheet) —
/// everything else shares this one so screens see the same data without
/// copying it between view models.
///
/// The lists are seeded locally for now. When the endpoints land, swap the
/// bodies of the private `_fetch*` methods for API calls — the views do not
/// need to change.
class HomeViewModel extends ChangeNotifier {
  final SharedPrefs _sharedPrefs = SharedPrefs();

  // ---------------------------------------------------------------------------
  // Attached views
  //
  // Several screens share this view model, so instead of one view reference
  // there is a stack: each screen attaches on init and detaches on dispose,
  // and errors surface on whichever screen is on top.
  final List<HomeScreenView> _views = [];

  void init({required HomeScreenView view}) {
    view.setViewModel(this);
    _views.add(view);
  }

  void detach(HomeScreenView view) => _views.remove(view);

  void _showError(String msg) {
    if (_views.isNotEmpty) _views.last.showError(msg);
  }

  // ---------------------------------------------------------------------------
  // Dashboard shell: which tab is selected.

  /// Owned here (not by the dashboard) so any screen can switch tabs through
  /// the view model without reaching for the dashboard's state.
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

  // ---------------------------------------------------------------------------
  // Service location: the one address the whole app works against.
  //
  // The dashboard gates on it at launch, the Home header prints it, and the
  // booking flow starts from it. Once chosen it is written to shared
  // preferences, which is what stops the picker from reappearing on the next
  // launch.

  UserLocation? _location;
  UserLocation? get location => _location;

  bool _locationLoaded = false;

  /// True once the stored value has been read. The dashboard waits for this
  /// before deciding whether to open the picker, so a slow disk read cannot
  /// flash the picker at someone who already has a location saved.
  bool get locationLoaded => _locationLoaded;

  /// Whether first-launch selection is still owed.
  bool get needsSelection => _locationLoaded && _location == null;

  String get locationLabel => _location?.label ?? 'Set your location';
  String get locationAddress => _location?.displayAddress ?? '';

  Future<void> loadLocation() async {
    try {
      // Bounded so a stalled storage read cannot leave the dashboard waiting
      // on a decision it can make without it.
      final String? stored = await _sharedPrefs.getServiceLocation().timeout(
        const Duration(seconds: 5),
      );
      _location = UserLocation.decode(stored);
    } catch (e) {
      log(e.toString(), name: 'loadLocation | catch | HomeViewModel');
      _location = null;
    } finally {
      _locationLoaded = true;
      notifyListeners();
    }
  }

  /// Stores the picked location. The in-memory value is updated first so the
  /// UI never waits on the disk write to reflect the user's choice.
  Future<void> setLocation(UserLocation location) async {
    _location = location;
    notifyListeners();
    try {
      await _sharedPrefs.saveServiceLocation(location.encode());
    } catch (e) {
      log(e.toString(), name: 'setLocation | catch | HomeViewModel');
    }
  }

  /// Used on sign-out, so the next user is asked where they are.
  Future<void> clearLocation() async {
    _location = null;
    notifyListeners();
    await _sharedPrefs.clearServiceLocation();
  }

  // ---------------------------------------------------------------------------
  // Home tab: greeting, wallet balance, service categories and the featured
  // tasker list.

  bool _loading = true;
  bool get loading => _loading;

  String _userName = '';
  String get userName => _userName;

  List<ServiceCategory> _allCategories = const [];
  List<Tasker> _featuredTaskers = const [];

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// Both lists are filtered by the same search field, so typing "elec"
  /// narrows the grid and the tasker list together.
  List<ServiceCategory> get categories {
    if (_searchQuery.isEmpty) return _allCategories;
    return _allCategories
        .where((c) => c.label.toLowerCase().contains(_searchQuery))
        .toList();
  }

  List<Tasker> get taskers {
    if (_searchQuery.isEmpty) return _featuredTaskers;
    return _featuredTaskers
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

  /// Called once from the Home tab's `initState`. The first `notifyListeners`
  /// would land mid-build, so the load is deferred to after the frame, which
  /// keeps the loading state honest without marking the provider dirty while
  /// it is building.
  void bootHome() {
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  Future<void> load() async {
    try {
      _loading = true;
      notifyListeners();
      _userName = await _greetingName();
      _allCategories = await _fetchCategories();
      _featuredTaskers = await _fetchFeaturedTaskers();
    } catch (e) {
      log(e.toString(), name: 'load | catch | HomeViewModel');
      _showError('Could not load your dashboard');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Pull-to-refresh on the Home tab.
  Future<void> refresh() => load();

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

  // ---------------------------------------------------------------------------
  // Available taskers: everyone offering the tapped service category, sorted
  // by the selected chip. State survives pushing into a profile and back, and
  // is reset whenever a category is opened from Home.

  ServiceCategory? _category;
  ServiceCategory? get category => _category;

  bool _categoryLoading = true;
  bool get categoryLoading => _categoryLoading;

  List<Tasker> _categoryResults = const [];

  TaskerFilter _filter = TaskerFilter.nearest;
  TaskerFilter get filter => _filter;

  /// The user's budget: the most they are willing to pay per hour. Null means
  /// they have not set one, which is not the same as setting it to the top of
  /// the range — it keeps the cap correct while the results are still loading
  /// and the range is not yet known.
  double? _maxRate;

  /// Cheapest and dearest tasker in the unfiltered results, rounded outwards
  /// to whole dollars. Taken from the source list rather than the visible one,
  /// so the slider's range does not collapse as the user narrows it.
  double get rateFloor {
    if (_categoryResults.isEmpty) return 0;
    return _categoryResults
        .map((t) => t.hourlyRate)
        .reduce((a, b) => a < b ? a : b)
        .floorToDouble();
  }

  double get rateCeiling {
    if (_categoryResults.isEmpty) return 0;
    return _categoryResults
        .map((t) => t.hourlyRate)
        .reduce((a, b) => a > b ? a : b)
        .ceilToDouble();
  }

  /// The cap in force. Defaults to the top of the range, which lets everyone
  /// through — so "no budget set" and "budget set to the maximum" behave
  /// identically without the view having to special-case either.
  double get maxRate => _maxRate ?? rateCeiling;

  /// True once the budget actually excludes someone, which is what lights the
  /// filter chip up.
  bool get hasRateFilter => _maxRate != null && _maxRate! < rateCeiling;

  /// Whether a budget is worth offering at all: one result, or a set that all
  /// charge the same, gives the slider nothing to do.
  bool get canFilterByRate =>
      _categoryResults.length > 1 && rateCeiling > rateFloor;

  /// Sorting happens on the way out rather than in place, so switching chips
  /// never loses a tasker or reorders the source list.
  List<Tasker> get categoryTaskers {
    final List<Tasker> list = _categoryResults
        .where(
          (t) =>
              (_filter != TaskerFilter.eliteOnly || t.isElite) &&
              _withinBudget(t),
        )
        .toList();
    switch (_filter) {
      case TaskerFilter.nearest:
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case TaskerFilter.topRated:
      case TaskerFilter.eliteOnly:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  /// A hair of tolerance, so a $45 tasker is not excluded from a $45 budget by
  /// floating-point noise.
  bool _withinBudget(Tasker tasker) => tasker.hourlyRate <= maxRate + 0.001;

  int get resultCount => categoryTaskers.length;

  /// How many results the chip filter alone leaves, before any budget. The
  /// denominator in the filter sheet's "3 of 4".
  int get categoryTaskerCount => countWithinRate(rateCeiling);

  /// How many taskers a given budget would leave. The filter sheet calls this
  /// as the slider moves, so the user sees the cost of tightening it before
  /// they commit.
  int countWithinRate(double rate) => _categoryResults
      .where(
        (t) =>
            (_filter != TaskerFilter.eliteOnly || t.isElite) &&
            t.hourlyRate <= rate + 0.001,
      )
      .length;

  String get resultLabel {
    final int count = resultCount;
    final String taskers = 'tasker${count == 1 ? '' : 's'}';
    // The budget is stated in the count line as well as on the chip: it is the
    // reason the list is short, and that should not need hunting for.
    if (hasRateFilter) {
      return '$count $taskers under ${rateLabel(maxRate)}/hr near you';
    }
    return '$count $taskers available near you';
  }

  /// What the filter chip reads when a budget is set.
  String get rateFilterLabel => 'Up to ${rateLabel(maxRate)}';

  /// Whole dollars — rates are seeded and shown without cents everywhere else.
  static String rateLabel(double rate) => '\$${rate.toStringAsFixed(0)}';

  void setFilter(TaskerFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  /// Applies a budget. Setting it to the top of the range clears the filter
  /// rather than storing a cap that excludes nobody.
  void setMaxRate(double rate) {
    final double clamped = rate.clamp(rateFloor, rateCeiling);
    _maxRate = clamped >= rateCeiling ? null : clamped;
    notifyListeners();
  }

  void clearRateFilter() {
    if (_maxRate == null) return;
    _maxRate = null;
    notifyListeners();
  }

  /// Called from the results screen's `initState`, so the fields are set
  /// synchronously (visible in the first build) and the fetch is deferred to
  /// after the frame.
  void openCategory(ServiceCategory category) {
    _category = category;
    _categoryResults = const [];
    _filter = TaskerFilter.nearest;
    // A budget set while shopping for an electrician should not silently
    // follow the user into cleaning, where the going rate is different.
    _maxRate = null;
    _categoryLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => loadCategory());
  }

  Future<void> loadCategory() async {
    try {
      _categoryLoading = true;
      notifyListeners();
      _categoryResults = await _fetchCategoryTaskers();
    } catch (e) {
      log(e.toString(), name: 'loadCategory | catch | HomeViewModel');
      _showError('Could not load taskers near you');
    } finally {
      _categoryLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshCategory() => loadCategory();

  /// Optimistic: the heart flips immediately and the call to persist it can
  /// catch up. A failure there is not worth taking the list down for.
  ///
  /// One tasker can be on screen in three places at once (featured list,
  /// category results, open profile); flipping it here keeps all of them in
  /// agreement — the payoff of sharing one view model.
  void toggleFavorite(Tasker tasker) {
    Tasker flip(Tasker t) =>
        t.id == tasker.id ? t.copyWith(isFavorite: !t.isFavorite) : t;
    _categoryResults = _categoryResults.map(flip).toList();
    _featuredTaskers = _featuredTaskers.map(flip).toList();
    if (_profileTasker != null) _profileTasker = flip(_profileTasker!);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Tasker profile: the tasker arrives from the previous screen so the header
  // can paint immediately; only the reviews are fetched, which is why
  // [profileLoading] never blanks the page.

  Tasker? _profileTasker;
  Tasker? get profileTasker => _profileTasker;

  bool _profileLoading = true;
  bool get profileLoading => _profileLoading;

  List<TaskerReview> _reviews = const [];
  List<TaskerReview> get reviews => _reviews;

  /// Called from the profile screen's `initState` — same synchronous-set,
  /// deferred-fetch shape as [openCategory].
  void openProfile(Tasker tasker) {
    _profileTasker = tasker;
    _reviews = const [];
    _profileLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => loadReviews());
  }

  Future<void> loadReviews() async {
    try {
      _profileLoading = true;
      notifyListeners();
      _reviews = await _fetchReviews();
    } catch (e) {
      log(e.toString(), name: 'loadReviews | catch | HomeViewModel');
      _showError('Could not load reviews');
    } finally {
      _profileLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() => loadReviews();

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Seed data, to be replaced by API calls.
  //
  // The wallet balance is deliberately not here: `WalletViewModel` owns the
  // money, and both dashboard headers read it from there so a top-up shows up
  // on every tab at once.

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

  /// The featured list opens straight into the profile screen, so these carry
  /// the full profile payload rather than just the card fields.
  Future<List<Tasker>> _fetchFeaturedTaskers() async => const [
    Tasker(
      id: '1',
      name: 'Marcus Jensen',
      profession: 'Electrician',
      title: 'Master Electrician',
      photoUrl: 'https://i.pravatar.cc/150?img=12',
      rating: 4.9,
      jobsDone: 234,
      reviewCount: 234,
      distanceKm: 2.3,
      hourlyRate: 45,
      isElite: true,
      availability: 'Today 3:00 PM',
      experienceYears: 5,
      about:
          'Licensed electrician with over 5 years of experience in '
          'residential and commercial electrical work. Specialized in '
          'installations, repairs, and emergency services. Available for '
          'same-day appointments.',
      skills: [
        'Wiring',
        'Fixtures',
        'Emergency Repair',
        'Installation',
        'Troubleshooting',
        'Circuit Breakers',
      ],
      certifications: [
        'Licensed Master Electrician',
        'Safety Certified',
        'Background Verified',
      ],
    ),
    Tasker(
      id: '2',
      name: 'Daniel Rivera',
      profession: 'Plumbing',
      title: 'Master Plumber',
      photoUrl: 'https://i.pravatar.cc/150?img=33',
      rating: 4.8,
      jobsDone: 187,
      reviewCount: 187,
      distanceKm: 3.1,
      hourlyRate: 38,
      isElite: true,
      availability: 'Today 5:30 PM',
      experienceYears: 7,
      about:
          'Plumber with 7 years on residential jobs, from dripping taps to '
          'full bathroom re-pipes. Same-day call-outs for leaks and blockages.',
      skills: [
        'Leak Repair',
        'Fixtures',
        'Emergency Repair',
        'Drain Cleaning',
        'Water Heaters',
      ],
      certifications: ['Licensed Plumber', 'Safety Certified', 'Background Verified'],
    ),
    Tasker(
      id: '3',
      name: 'Omar Haddad',
      profession: 'Painter',
      title: 'Interior & Exterior Painter',
      photoUrl: 'https://i.pravatar.cc/150?img=15',
      rating: 4.7,
      jobsDone: 142,
      reviewCount: 142,
      distanceKm: 1.8,
      hourlyRate: 32,
      availability: 'Tomorrow 9:00 AM',
      experienceYears: 4,
      about:
          'Painter handling interiors, exteriors and wood finishes. Careful '
          'prep work and clean edges, with the site left tidy at the end of '
          'every day.',
      skills: ['Interior', 'Exterior', 'Wall Prep', 'Spray Finish', 'Wood Staining'],
      certifications: ['Trade Certified', 'Background Verified'],
    ),
  ];

  Future<List<Tasker>> _fetchCategoryTaskers() async => [
    _seed(
      id: '1',
      name: 'Marcus Jensen',
      photo: 'https://i.pravatar.cc/150?img=12',
      rating: 4.9,
      reviews: 234,
      distance: 2.3,
      rate: 45,
      availability: 'Today 3:00 PM',
      elite: true,
    ),
    _seed(
      id: '2',
      name: 'Daniel Rivera',
      photo: 'https://i.pravatar.cc/150?img=33',
      rating: 4.8,
      reviews: 187,
      distance: 3.1,
      rate: 38,
      availability: 'Today 5:30 PM',
      elite: true,
    ),
    _seed(
      id: '3',
      name: 'Omar Haddad',
      photo: 'https://i.pravatar.cc/150?img=15',
      rating: 4.7,
      reviews: 142,
      distance: 1.8,
      rate: 32,
      availability: 'Tomorrow 9:00 AM',
    ),
    _seed(
      id: '4',
      name: 'Yusuf Karim',
      photo: 'https://i.pravatar.cc/150?img=51',
      rating: 4.6,
      reviews: 96,
      distance: 4.4,
      rate: 29,
      availability: 'Tomorrow 11:00 AM',
    ),
  ];

  /// Every seeded tasker is described in terms of the category the user tapped,
  /// so the results read as a real answer to "who does electrical work".
  Tasker _seed({
    required String id,
    required String name,
    required String photo,
    required double rating,
    required int reviews,
    required double distance,
    required double rate,
    required String availability,
    bool elite = false,
  }) {
    final String trade = _category?.label ?? 'Handyman';
    return Tasker(
      id: id,
      name: name,
      profession: trade,
      title: 'Master $trade',
      photoUrl: photo,
      rating: rating,
      jobsDone: reviews,
      reviewCount: reviews,
      distanceKm: distance,
      hourlyRate: rate,
      isElite: elite,
      availability: availability,
      experienceYears: 5,
      about:
          'Licensed ${trade.toLowerCase()} with over 5 years of '
          'experience in residential and commercial work. Specialized in '
          'installations, repairs, and emergency services. Available for '
          'same-day appointments.',
      skills: _skillsFor(_category?.id ?? ''),
      certifications: [
        'Licensed Master $trade',
        'Safety Certified',
        'Background Verified',
      ],
    );
  }

  /// Trade-specific skill tags. The first three are what the result card
  /// shows, so they are ordered most-recognisable first.
  static List<String> _skillsFor(String categoryId) => switch (categoryId) {
    'plumbing' => const [
      'Leak Repair',
      'Fixtures',
      'Emergency Repair',
      'Drain Cleaning',
      'Water Heaters',
      'Pipe Fitting',
    ],
    'painter' => const [
      'Interior',
      'Exterior',
      'Wall Prep',
      'Spray Finish',
      'Wood Staining',
      'Colour Matching',
    ],
    'carpentry' => const [
      'Furniture',
      'Cabinets',
      'Door Fitting',
      'Framing',
      'Flooring',
      'Repairs',
    ],
    'cleaning' => const [
      'Deep Clean',
      'Kitchen',
      'Bathroom',
      'Move-out Clean',
      'Carpets',
      'Windows',
    ],
    _ => const [
      'Wiring',
      'Fixtures',
      'Emergency Repair',
      'Installation',
      'Troubleshooting',
      'Circuit Breakers',
    ],
  };

  Future<List<TaskerReview>> _fetchReviews() async => const [
    TaskerReview(
      id: '1',
      authorName: 'John Smith',
      authorPhotoUrl: 'https://i.pravatar.cc/150?img=8',
      postedAgo: '2 weeks ago',
      rating: 5,
      comment:
          'Excellent work! Very professional and completed the job quickly.',
    ),
    TaskerReview(
      id: '2',
      authorName: 'Aisha Noor',
      authorPhotoUrl: 'https://i.pravatar.cc/150?img=45',
      postedAgo: '3 weeks ago',
      rating: 5,
      comment:
          'Arrived on time, explained everything clearly and left the place '
          'spotless. Would hire again.',
    ),
    TaskerReview(
      id: '3',
      authorName: 'David Chen',
      authorPhotoUrl: 'https://i.pravatar.cc/150?img=68',
      postedAgo: 'a month ago',
      rating: 4,
      comment: 'Good job overall, fair price and friendly throughout.',
    ),
  ];
}
