import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/dashboard_overview.dart';
import 'package:latache/Home/model/service_category.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_query.dart';
import 'package:latache/Home/model/tasker_review.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/core/shared_prefs.dart';
import 'package:latache/sdk/network/flutter_dio.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/services/addresses_service.dart';
import 'package:latache/services/dashboard_service.dart';
import 'package:latache/services/favorites_service.dart';
import 'package:latache/services/service_catalog_service.dart';
import 'package:latache/services/tasker_api_service.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

/// The sort chips above the category results.
///
/// They are three points on the backend's `sort=` enum plus its `isElite`
/// flag, not a client-side reordering — switching a chip re-runs the search.
enum TaskerFilter { nearest, topRated, eliteOnly }

extension TaskerFilterX on TaskerFilter {
  /// The words on the chip. The sibling labels live in `status_labels.dart`,
  /// but this enum is declared here, so putting its own there would have the
  /// locale layer importing a view model.
  String localizedLabel(BuildContext context) =>
      labelIn(AppLocalizations.of(context));

  String labelIn(AppLocalizations text) => switch (this) {
    TaskerFilter.nearest => text.sortNearest,
    TaskerFilter.topRated => text.sortTopRated,
    TaskerFilter.eliteOnly => text.filterEliteOnly,
  };

  /// Elite is a filter rather than an ordering, so it keeps the rating sort
  /// underneath it — the best of the elite come first.
  TaskerSort get sort => switch (this) {
    TaskerFilter.nearest => TaskerSort.nearest,
    TaskerFilter.topRated => TaskerSort.ratingDesc,
    TaskerFilter.eliteOnly => TaskerSort.ratingDesc,
  };

  bool get eliteOnly => this == TaskerFilter.eliteOnly;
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
/// It talks to four endpoints through four services:
///
/// * `GET /api/dashboard/overview` — the greeting, the balance and the metrics
/// * `GET /api/services` — the Home category grid
/// * `GET /api/taskers` (+ `/:id`, `/:id/reviews`) — the results and profile
/// * `GET|POST|DELETE /api/favorites/taskers` — the hearts
/// * `GET /api/addresses` — seeds the service location at launch
class HomeViewModel extends ChangeNotifier {
  /// The services are injected so tests can hand in a fake [IDio] without a
  /// network; in the app they are built on the shared [FlutterDio], which is
  /// what attaches the bearer token.
  HomeViewModel({
    DashboardService? dashboard,
    ServiceCatalogService? catalog,
    TaskerApiService? taskerApi,
    FavoritesService? favorites,
    AddressesService? addresses,
  }) : _dashboard = dashboard ?? DashboardService(FlutterDio()),
       _catalog = catalog ?? ServiceCatalogService(FlutterDio()),
       _taskerApi = taskerApi ?? TaskerApiService(FlutterDio()),
       _favorites = favorites ?? FavoritesService(FlutterDio()),
       _addresses = addresses ?? AddressesService(FlutterDio());

  final SharedPrefs _sharedPrefs = SharedPrefs();
  final DashboardService _dashboard;
  final ServiceCatalogService _catalog;
  final TaskerApiService _taskerApi;
  final FavoritesService _favorites;
  final AddressesService _addresses;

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

  /// Every network failure in this view model ends here: the API's own message
  /// when it sent one — "No taskers found in this area" is more use than
  /// "Something went wrong" — and the screen's fallback when it did not.
  void _showApiError(Object error, String fallback) {
    final ApiError apiError = ApiError.from(error);
    log(
      '${apiError.statusCode} ${apiError.displayMessage}',
      name: 'HomeViewModel',
    );
    _showError(
      apiError.displayMessage.isEmpty ? fallback : apiError.displayMessage,
    );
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

  /// Decides whether a tab may be opened, and says why not when it may not.
  ///
  /// Installed by the dashboard, which is what knows about the session and the
  /// sign-in sheet. Null outside it, where every tab is open.
  bool Function(int index)? tabGuard;

  /// Switches tab programmatically, e.g. a Home shortcut opening Tasks.
  ///
  /// Asks [tabGuard] first, exactly as a tap on the nav bar does, so a guest
  /// cannot be walked into an account tab by a button instead of the bar.
  void goToTab(int index) {
    if (tabGuard?.call(index) == false) return;
    tabController.jumpToTab(index);
  }

  // ---------------------------------------------------------------------------
  // Service location: the one address the whole app works against.
  //
  // The dashboard gates on it at launch, the Home header prints it, and every
  // tasker search is centred on it. Once chosen it is written to shared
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

  String get locationLabel => _location?.label ?? appText.uiSetYourLocation;
  String get locationAddress => _location?.displayAddress ?? '';

  /// Where `lat`/`lng` are taken from. A place picked from search carries no
  /// coordinates until it is resolved, so the API guide's test coordinates
  /// stand in rather than the search being sent without a centre.
  double get searchLatitude => _location?.latitude ?? FALLBACK_LATITUDE;
  double get searchLongitude => _location?.longitude ?? FALLBACK_LONGITUDE;

  /// Where the app is centred at launch, in order of authority:
  ///
  /// 1. **A signed-in customer's default saved address**, from
  ///    `GET /api/addresses`. It is what the Saved Addresses screen changes, so
  ///    it has to win, or a new default would be ignored on the next launch.
  /// 2. **The location stored on this phone** — what a guest picked, or the
  ///    last one used when the account could not be read.
  /// 3. Nothing — [needsSelection] goes true and the picker opens.
  Future<void> loadLocation() async {
    UserLocation? stored;
    try {
      // Bounded so a stalled storage read cannot leave the dashboard waiting
      // on a decision it can make without it.
      stored = UserLocation.decode(
        await _sharedPrefs.getServiceLocation().timeout(
          const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      log(e.toString(), name: 'loadLocation | catch | HomeViewModel');
    }

    // A signed-in customer's default address wins over this phone's copy. The
    // first-run pick is stored on the phone too, and preferring that copy kept
    // the app on it after the default changed — on another device, or here
    // once the copy had gone stale. The phone's copy is the fallback: for a
    // guest, who has no addresses, and when the account cannot be read.
    _location = await _defaultSavedAddress() ?? stored;

    _locationLoaded = true;
    notifyListeners();
  }

  /// On signing in: the account's default address replaces whatever was picked
  /// before, as a guest — the account is where the customer has said they
  /// want taskers, and a launch already starts there. With no saved address
  /// the guest's pick is kept; with no location at all, [loadLocation] runs
  /// as normal (and the picker asks).
  ///
  /// Through [setLocation], so Home's nearby taskers follow the move.
  Future<void> adoptAccountLocation() async {
    if (!readsAccount) return;
    final UserLocation? account = await _defaultSavedAddress();
    if (account != null) {
      _locationLoaded = true;
      await setLocation(account);
      return;
    }
    if (_location == null) await loadLocation();
  }

  /// The customer's default saved address as a service location, or null when
  /// they have none, are signed out, or the call fails.
  ///
  /// Silent on failure by design: this runs before the first frame, and the
  /// only consequence of not answering is the picker opening — which is the
  /// same thing that happens to a customer with no addresses at all. A toast
  /// here would be reporting a problem the user cannot act on.
  Future<UserLocation?> _defaultSavedAddress() async {
    // A guest has no saved addresses; the picker is the only way they set one.
    if (!readsAccount) return null;
    try {
      final PagedResponse<SavedAddress> page = await _addresses
          .addresses()
          .timeout(const Duration(seconds: 5));
      // Recorded so [setLocation] knows whether a first-run pick is this
      // account's first address. Only set on a call that actually answered: a
      // failed fetch leaves it pessimistic, so a network blip cannot cause a
      // duplicate row to be created.
      _accountHasAddresses = page.items.isNotEmpty;
      if (page.items.isEmpty) return null;
      // The service sorts the default to the front; the search covers an
      // account whose rows somehow name none.
      final SavedAddress address = page.items.firstWhere(
        (a) => a.isDefault,
        orElse: () => page.items.first,
      );
      return address.toUserLocation();
    } catch (e) {
      log(e.toString(), name: '_defaultSavedAddress | catch | HomeViewModel');
      return null;
    }
  }

  /// Whether `GET /api/addresses` has been seen to hold at least one row.
  ///
  /// Pessimistic by default: [setLocation] only writes a new address when this
  /// is known to be false, so an unanswered fetch means nothing is written
  /// rather than something being written twice.
  bool _accountHasAddresses = true;

  /// Stores the picked location. The in-memory value is updated first so the
  /// UI never waits on the disk write to reflect the user's choice.
  ///
  /// Pass [save] to also keep it as a saved address — `POST /api/addresses`.
  /// That is for the **first-run picker only**, where the customer has no
  /// address at all and the place they name is, by definition, their default.
  /// A later change of location does not save: someone browsing taskers in
  /// another district has not asked for a new address book entry, and silently
  /// writing one would move the default out from under their bookings.
  Future<void> setLocation(UserLocation location, {bool save = false}) async {
    final UserLocation? previous = _location;
    _location = location;
    notifyListeners();
    try {
      await _sharedPrefs.saveServiceLocation(location.encode());
    } catch (e) {
      log(e.toString(), name: 'setLocation | catch | HomeViewModel');
    }
    if (save) await _saveAsAddress(location);

    // Home's "nearby" list was fetched around the old place. Without this it
    // went on showing those taskers — and their distances — until a pull to
    // refresh, so a new address looked as if it had not taken.
    final bool moved =
        previous == null ||
        previous.latitude != location.latitude ||
        previous.longitude != location.longitude;
    if (_homeLoaded && moved) {
      await _loadNearbyTaskers();
      notifyListeners();
    }
  }

  /// `POST /api/addresses` — keeps a first-run location as the customer's
  /// default saved address, so the next launch reads it back from the account
  /// rather than asking again, and it is there to pick on the booking form.
  ///
  /// Silent either way. The user asked to set their location, not to manage an
  /// address book: a toast for a write they did not request would be noise,
  /// and a failure costs them nothing they can see — the location still works,
  /// it is just held on the device instead of the account.
  Future<void> _saveAsAddress(UserLocation location) async {
    if (_accountHasAddresses) return;
    final String line = location.displayAddress.trim();
    if (line.isEmpty) return;

    try {
      await _addresses.create(
        AddressRequest(
          label: location.label.trim().isEmpty
              ? appText.uiCurrentLocation
              : location.label.trim(),
          address: line,
          latitude: location.latitude,
          longitude: location.longitude,
          isDefault: true,
        ),
      );
      _accountHasAddresses = true;
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_saveAsAddress | catch | HomeViewModel',
      );
    }
  }

  /// Used on sign-out, so the next user is asked where they are.
  Future<void> clearLocation() async {
    _location = null;
    // The next account starts unknown, not inheriting this one's answer.
    _accountHasAddresses = true;
    notifyListeners();
    await _sharedPrefs.clearServiceLocation();
  }

  /// The customer deleted the address the app was working from, and has none
  /// left. Drops the cached location so the picker asks again.
  ///
  /// The cached location is a *copy* of the address, not a reference to it, so
  /// deleting the address alone leaves the app pointed at somewhere the account
  /// no longer holds — and it survives a restart, because [loadLocation]
  /// prefers the stored copy over the account.
  ///
  /// Unlike [clearLocation], which hands the app to the next user, this records
  /// that the account now holds **no** addresses: the place picked next is this
  /// customer's first, and worth keeping on the account rather than only here.
  Future<void> forgetLocation() async {
    _location = null;
    _accountHasAddresses = false;
    notifyListeners();
    try {
      await _sharedPrefs.clearServiceLocation();
    } catch (e) {
      log(e.toString(), name: 'forgetLocation | catch | HomeViewModel');
    }
  }

  // ---------------------------------------------------------------------------
  // Home tab: greeting, service categories and the featured tasker list.

  bool _loading = true;
  bool get loading => _loading;

  /// The greeting name, read from shared preferences at launch and replaced by
  /// the dashboard's own `customer.firstName` the moment it lands. The stored
  /// one is a cache — it lets the header paint before the network answers.
  String _userName = '';
  String get userName => _overview?.customer.firstName.isNotEmpty == true
      ? _overview!.customer.firstName
      : _userName;

  // ---------------------------------------------------------------------------
  // Dashboard overview: `GET /api/dashboard/overview`.
  //
  // One call for the three things the app used to state from local sources —
  // the greeting name, the wallet balance, and the numbers behind the Tasks
  // tab's stat tiles. Both dashboard tabs read it from here, which is why it
  // lives on this app-wide view model rather than on either screen.

  DashboardOverview? _overview;
  DashboardOverview? get overview => _overview;

  bool _overviewLoaded = false;

  /// True until the first attempt has come back, successfully or not.
  ///
  /// The header reads it to shimmer the greeting and the balance rather than
  /// printing what it had lying around: the cached sign-in name and the
  /// wallet's own figure are both stand-ins, and showing them as if they were
  /// this account's real numbers is worse than showing nothing yet.
  bool get overviewLoading => !_overviewLoaded;

  bool _overviewBooted = false;

  /// Called once by the dashboard shell, for the same reason it warms the
  /// wallet and the profile: the greeting, the balance and the metrics appear
  /// on tabs that are not Home, so leaving the Home tab to fetch them would
  /// leave the Tasks tab showing derived numbers until Home was first opened.
  /// Whether the app is acting as someone with an account.
  ///
  /// `GET /api/dashboard/overview` carries the greeting, the balance and the
  /// stat tiles — all of which belong to a person. Three screens boot it (the
  /// shell, Home and Tasks, since any of them can be the first one built), so
  /// the guard lives here rather than being repeated at each call site and
  /// forgotten at the next one.
  ///
  /// Defaults to true: a view model with no shell above it — a screen under
  /// test, a header rendered on its own — behaves as it always has. The
  /// dashboard turns it off for a guest, and back on when they sign in.
  /// Setting it never notifies synchronously: it is set from the shell's
  /// `initState`, where a `notifyListeners` would land mid-build.
  bool get readsAccount => _readsAccount;
  bool _readsAccount = true;

  set readsAccount(bool value) {
    if (_readsAccount == value) return;
    _readsAccount = value;
    // Hearts read while there was no account are an empty stand-in, not the
    // account's saved taskers. Signing in — at the gate on the heart itself,
    // most often — has to fetch the real ones, or every tasker they already
    // saved shows unsaved.
    if (value && _favoritesWithoutAccount) refreshFavorites();
  }

  void bootOverview() {
    if (_overviewBooted || !readsAccount) return;
    _overviewBooted = true;
    // Deferred to after the frame: this runs from the shell's `initState`, and
    // the first `notifyListeners` would otherwise land mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) => refreshOverview());
  }

  Future<void> refreshOverview() async {
    await _loadOverview();
    notifyListeners();
  }

  DashboardCustomer? get customer => _overview?.customer;

  /// The backend's headline metrics, or null until the call lands. The Tasks
  /// tab prefers these over the figures it derives from its own buckets.
  DashboardMetrics? get metrics {
    final DashboardMetrics? reported = _overview?.metrics;
    // An all-zero block is indistinguishable from a missing one, so it is
    // treated as absent and the derived figures stand in.
    if (reported == null || reported.isEmpty) return null;
    return reported;
  }

  /// The balance the dashboard reports, already formatted in its own currency.
  /// Null until the call lands, in which case the Wallet tab's number stands
  /// in — the two headers must never show different money.
  String? get walletBalanceLabel => _overview?.wallet.balanceLabel;

  double? get walletBalance => _overview?.wallet.availableBalance;

  /// The customer's next task as the dashboard summarises it. The Tasks tab's
  /// reminder card uses the richer `GET /api/bookings/next` instead; this is
  /// here for anything on the dashboard that only needs the headline.
  DashboardNextTask? get nextTask => _overview?.nextTask;

  /// Spend per month, parsed and ready. Nothing charts it yet.
  List<MonthlySpend> get monthlySpend => _overview?.monthlySpend ?? const [];

  List<ServiceCategory> _allCategories = const [];
  List<Tasker> _featuredTaskers = const [];

  /// The whole catalogue, unfiltered by the search box — what the filter
  /// sheet's category chips are drawn from.
  List<ServiceCategory> get allCategories => _allCategories;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// Both lists are narrowed by the same search field, so typing "elec"
  /// narrows the grid and the tasker list together. It is done here rather
  /// than by re-querying: nine categories and nine taskers are already in
  /// hand, and a round trip per keystroke would be slower than the filter.
  List<ServiceCategory> get categories {
    if (_searchQuery.isEmpty) return _allCategories;
    return _allCategories
        .where(
          (c) =>
              c.label.toLowerCase().contains(_searchQuery) ||
              c.description.toLowerCase().contains(_searchQuery),
        )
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
  ///
  /// Not repeated once Home has loaded: a screen that is built again (a theme
  /// switch rebuilds what is on screen) must keep what it shows, not fall back
  /// to skeletons and call the API again. Changes that do need fresh data
  /// (language, location, pull to refresh) call [load] themselves.
  void bootHome() {
    if (_homeLoaded) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();

    _userName = await _greetingName();
    // The hearts are wanted by both lists below, so they are read first — and
    // a signed-out user simply has none, which is not worth an error.
    await _loadFavorites();
    await _loadOverview();

    // The two lists are independent calls: a catalogue that fails should not
    // also blank the taskers, so each reports its own failure and the other
    // still renders.
    try {
      final PagedResponse<ServiceCategory> page = await _catalog.services(
        limit: HOME_CATEGORY_LIMIT,
      );
      _allCategories = page.items;
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadCategories);
    }

    await _loadNearbyTaskers();

    _loading = false;
    _homeLoaded = true;
    notifyListeners();
  }

  /// Whether [load] has run at least once, so there is a Home list that a
  /// change of location would leave out of date.
  bool _homeLoaded = false;

  /// Which chip is picked above Home's Nearby Taskers: the closest, the best
  /// rated nearby, or only Elite taskers nearby.
  TaskerFilter _homeFilter = TaskerFilter.nearest;
  TaskerFilter get homeFilter => _homeFilter;

  bool _homeTaskersLoading = false;

  /// True while a chip change is fetching its taskers.
  bool get homeTaskersLoading => _homeTaskersLoading;

  /// Counts Nearby Taskers requests, so an answer to a chip the user has
  /// already moved off is dropped instead of overwriting the newer one.
  int _homeTaskersRequest = 0;

  /// Picks a chip above Nearby Taskers and fetches what it asks for.
  Future<void> setHomeFilter(TaskerFilter filter) async {
    if (_homeFilter == filter) return;
    _homeFilter = filter;
    _homeTaskersLoading = true;
    notifyListeners();
    await _loadNearbyTaskers();
    _homeTaskersLoading = false;
    notifyListeners();
  }

  /// The taskers around the current location, narrowed by [homeFilter].
  /// Elite keeps the distance order, so it reads as "Elite taskers near
  /// you" rather than "the best Elite taskers anywhere in range".
  Future<void> _loadNearbyTaskers() async {
    final int request = ++_homeTaskersRequest;
    try {
      final TaskerPage page = await _taskerApi.taskers(
        TaskerQuery(
          latitude: searchLatitude,
          longitude: searchLongitude,
          sort: _homeFilter == TaskerFilter.topRated
              ? TaskerSort.ratingDesc
              : TaskerSort.nearest,
          isElite: _homeFilter.eliteOnly,
          // A handful on Home; "View All" pages through the rest.
          limit: HOME_FEATURED_LIMIT,
        ),
      );
      if (request != _homeTaskersRequest) return;
      _featuredTaskers = _withFavorites(page.taskers);
    } catch (e) {
      if (request != _homeTaskersRequest) return;
      // After a chip change, the list still on screen belongs to the old
      // chip; showing it under the new one would mislabel it.
      if (_homeTaskersLoading) _featuredTaskers = const [];
      _showApiError(e, appText.errCouldNotLoadTaskersNearby);
    }
  }

  /// Pull-to-refresh on the Home tab.
  Future<void> refresh() => load();

  /// The greeting is cosmetic, so a storage hiccup falls back to a neutral
  /// name instead of taking the whole screen down with it.
  Future<String> _greetingName() async {
    // A guest has no name to be greeted by, and "Welcome back" is wrong for
    // someone who has never been here. The header says something else when
    // this is empty.
    if (!readsAccount) return '';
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
  // Available taskers: everyone offering the tapped service category, narrowed
  // by the filter sheet and ordered by the selected chip.
  //
  // The state survives pushing into a profile and back, and is reset whenever
  // a category is opened from Home. Every filter here except the rating is
  // applied by the backend, so the list on screen is always exactly what the
  // last request asked for.

  ServiceCategory? _category;
  ServiceCategory? get category => _category;

  bool _categoryLoading = true;
  bool get categoryLoading => _categoryLoading;

  /// Separate from [categoryLoading] so the next page arrives underneath the
  /// results already on screen rather than replacing them with a skeleton.
  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;

  List<Tasker> _categoryResults = const [];
  List<Tasker> get categoryTaskers => _categoryResults;

  TaskerFilter _filter = TaskerFilter.nearest;
  TaskerFilter get filter => _filter;

  TaskerQuery _query = const TaskerQuery();

  /// What the results on screen were asked for. The filter sheet opens on
  /// this and hands back a modified copy.
  TaskerQuery get query => _query;

  int _totalResults = 0;
  int _totalPages = 1;

  /// The backend's count, which is the honest one — the list holds only the
  /// pages fetched so far.
  int get resultCount => _totalResults;

  bool get hasMoreTaskers => _query.page < _totalPages;

  bool get hasActiveFilters => _query.isFiltered;
  int get activeFilterCount => _query.activeCount;

  /// What the booking screens call this job: the trade the user tapped.
  String get serviceName => _category?.label ?? '';

  /// The currency the current results are priced in, so the filter sheet's
  /// slider is labelled in the same money as the cards.
  ///
  /// From the category's own `rateLimits` when it has them — the same source
  /// the slider's bounds come from — and otherwise from the results. Never an
  /// assumed dollar sign: with neither, there is no price range to show anyway.
  String get currencySymbol {
    final String own = _category?.currencySymbol ?? '';
    if (own.isNotEmpty) return Currency.spaced(own);
    if (_categoryResults.isNotEmpty) {
      return _categoryResults.first.currency.symbol;
    }
    return '';
  }

  /// The bounds of the price slider.
  ///
  /// The category's own published `rateLimits` are preferred — they describe
  /// the trade rather than the handful of taskers who happen to be nearby —
  /// and the results fill in for a category that publishes none.
  double get priceFloor {
    final ServiceCategory? category = _category;
    if (category != null && category.hasRateLimits) {
      return category.minimumHourlyRate!.floorToDouble();
    }
    if (_categoryResults.isEmpty) return 0;
    return _categoryResults
        .map((t) => t.hourlyRate)
        .reduce((a, b) => a < b ? a : b)
        .floorToDouble();
  }

  double get priceCeiling {
    final ServiceCategory? category = _category;
    if (category != null && category.hasRateLimits) {
      return category.maximumHourlyRate!.ceilToDouble();
    }
    if (_categoryResults.isEmpty) return 0;
    return _categoryResults
        .map((t) => t.hourlyRate)
        .reduce((a, b) => a > b ? a : b)
        .ceilToDouble();
  }

  /// Whether a budget is worth offering at all: a range with nothing in it
  /// gives the slider nothing to do.
  bool get canFilterByPrice => priceCeiling > priceFloor;

  String get resultLabel {
    final int count = resultCount;
    final String taskers = 'tasker${count == 1 ? '' : 's'}';
    if (hasActiveFilters) return '$count $taskers match your filters';
    return '$count $taskers available near you';
  }

  /// Called from the results screen's `initState`, so the fields are set
  /// synchronously (visible in the first build) and the fetch is deferred to
  /// after the frame.
  void openCategory(ServiceCategory category) => _openSearch(category);

  /// "View All" on Home's Featured Taskers: the same search, filters, sort and
  /// paging as a category, just not narrowed to one trade — so the directory
  /// opens on the very taskers Home was showing, and carries on from there.
  /// It opens on the chip Home had picked, so Elite stays Elite.
  void openAllTaskers() => _openSearch(null, filter: _homeFilter);

  /// Whether the results are the whole directory rather than one trade.
  bool get showingAllTaskers => _category == null;

  /// A place the results screen is searching around for now, picked on the map
  /// or by search. It is not the app's location: it is forgotten when the
  /// screen is left, and the next search starts from the app's location again.
  UserLocation? _resultsPlace;

  /// What the results are centred on: the temporary place, else the app's
  /// location.
  UserLocation? get resultsLocation => _resultsPlace ?? _location;

  /// Searches the open results around [place], or around the app's own
  /// location when it is null.
  Future<void> searchAround(UserLocation? place) async {
    _resultsPlace = place;
    final UserLocation? centre = resultsLocation;
    _query = _query.copyWith(
      latitude: centre?.latitude ?? FALLBACK_LATITUDE,
      longitude: centre?.longitude ?? FALLBACK_LONGITUDE,
    );
    await loadCategory();
  }

  /// The results screen was left: the next search is around the app's
  /// location again. Quiet, because it runs while the screen is torn down.
  void forgetResultsPlace() => _resultsPlace = null;

  void _openSearch(
    ServiceCategory? category, {
    TaskerFilter filter = TaskerFilter.nearest,
  }) {
    _resultsPlace = null;
    _category = category;
    _categoryResults = const [];
    _totalResults = 0;
    _totalPages = 1;
    _filter = filter;
    // Filters set while shopping for an electrician should not silently follow
    // the user into cleaning, where the going rate and the trades differ.
    _query = TaskerQuery(
      serviceSlug: category?.filterSlug ?? '',
      latitude: searchLatitude,
      longitude: searchLongitude,
      sort: filter.sort,
      isElite: filter.eliteOnly,
      limit: TASKER_PAGE_LIMIT,
    );
    _categoryLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => loadCategory());
  }

  Future<void> loadCategory() async {
    try {
      _categoryLoading = true;
      notifyListeners();
      // Always from the top: a reload after a filter change must not land on
      // page three of the previous search.
      _query = _query.copyWith(page: 1);
      final TaskerPage page = await _taskerApi.taskers(_query);
      _categoryResults = _withFavorites(page.taskers);
      _totalResults = page.totalItems;
      _totalPages = page.totalPages;
    } catch (e) {
      _categoryResults = const [];
      _totalResults = 0;
      _totalPages = 1;
      _showApiError(e, appText.errCouldNotLoadTaskersNearby);
    } finally {
      _categoryLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshCategory() => loadCategory();

  /// Appends the next page. Silent on failure beyond the toast — the results
  /// already on screen stay exactly as they are.
  Future<void> loadMoreTaskers() async {
    if (_loadingMore || _categoryLoading || !hasMoreTaskers) return;
    try {
      _loadingMore = true;
      notifyListeners();
      final TaskerQuery next = _query.copyWith(page: _query.page + 1);
      final TaskerPage page = await _taskerApi.taskers(
        next,
        // Widening the radius mid-list would mix two different searches
        // together, so only the first page is allowed to fall back.
        widenIfEmpty: false,
      );
      _query = next;
      _categoryResults = [..._categoryResults, ..._withFavorites(page.taskers)];
      _totalResults = page.totalItems;
      _totalPages = page.totalPages;
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadMoreTaskers);
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  /// A sort chip. Elite Only also flips `isElite`, so the chip row and the
  /// query can never disagree about what was asked for.
  void setFilter(TaskerFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    _query = _query.copyWith(
      sort: filter.sort,
      isElite: filter.eliteOnly,
      page: 1,
    );
    loadCategory();
  }

  /// Applies what the filter sheet handed back and re-runs the search.
  void applyQuery(TaskerQuery query) {
    _query = query.copyWith(page: 1);
    loadCategory();
  }

  /// Clears everything the sheet can set, keeping the trade, the sort and the
  /// user's location.
  void resetFilters() {
    if (!_query.isFiltered) return;
    _query = _query.reset().copyWith(isElite: _filter.eliteOnly);
    loadCategory();
  }

  // ---------------------------------------------------------------------------
  // Favourites: the heart on every card, and the Saved Taskers list behind it,
  // both backed by /api/favorites/taskers.
  //
  // One request serves all of it. The Home load asks for a full page of saved
  // taskers, and that page fills the hearts on every card, the "Your Saved
  // Taskers" rail on Home, the count on the Profile tab and the first page of
  // the Saved Taskers screen — so a heart flipped anywhere is flipped
  // everywhere, which is the reason all of this lives on one view model.

  Set<String> _favoriteIds = <String>{};

  /// True when [_favoriteIds] was filled without an account — empty because
  /// there was nobody to ask, not because nothing is saved.
  bool _favoritesWithoutAccount = false;

  bool isFavorite(String taskerId) => _favoriteIds.contains(taskerId);

  /// How many saved taskers the Home rail shows before "See All".
  static const int savedRailSize = 10;

  /// The saved list, in the order the endpoint gives it.
  ///
  /// Unhearting a tasker does not take them off this list: the row stays, with
  /// an empty heart, until the list is next read from the server. That is the
  /// undo — a mis-tap on the Saved Taskers screen is one more tap to put back,
  /// rather than a row that vanished from under the thumb.
  List<Tasker> _savedTaskers = const [];
  List<Tasker> get savedTaskers => _savedTaskers;

  /// The ones still saved, for the Home rail, which is a shortcut to people
  /// you want to book — not a place to leave the ones you have just let go.
  List<Tasker> get savedTaskersPreview => _savedTaskers
      .where((tasker) => tasker.isFavorite)
      .take(savedRailSize)
      .toList(growable: false);

  /// The account's total, which can be more than has been loaded. Moved by
  /// every heart as it flips, so the Profile row agrees with the screen.
  int _savedTotal = 0;
  int get savedTaskerCount => _savedTotal < 0 ? 0 : _savedTotal;

  int _savedPage = 0;
  int _savedTotalPages = 1;
  bool get savedHasMore => _savedPage < _savedTotalPages;

  /// Whether a read has come back yet, successfully or not. Tells "no saved
  /// taskers" apart from "not asked yet", so an empty screen never flashes
  /// before the first answer.
  bool _savedLoaded = false;
  bool get savedLoaded => _savedLoaded;

  bool _savedLoading = false;
  bool get savedLoading => _savedLoading;

  bool _savedLoadingMore = false;
  bool get savedLoadingMore => _savedLoadingMore;

  /// The last read failed. With nothing on screen the Saved Taskers screen
  /// shows it; with a list already there, that list is kept.
  bool _savedFailed = false;
  bool get savedFailed => _savedFailed;

  /// Re-reads the hearts and re-stamps every tasker on screen with them.
  /// Returns whether the read succeeded.
  Future<bool> refreshFavorites() async {
    final bool ok = await _loadFavorites();
    // A heart flipped while this was in flight is newer than the answer. The
    // usual case is the reason this exists: a guest taps a heart, signs in at
    // the gate — which starts this read — and the gate then saves the heart,
    // whose write the read had already raced past. So a tasker hearted on
    // screen but missing from the answer is kept saved, and kept on the list.
    for (final Tasker tasker in [
      ..._categoryResults,
      ..._featuredTaskers,
      ?_profileTasker,
    ]) {
      if (!tasker.isFavorite || _favoriteIds.contains(tasker.id)) continue;
      _favoriteIds = {..._favoriteIds, tasker.id};
      if (!_savedTaskers.any((saved) => saved.id == tasker.id)) {
        _savedTaskers = [tasker, ..._savedTaskers];
        _savedTotal++;
      }
    }
    _restampFavorites();
    notifyListeners();
    return ok;
  }

  /// Pull-to-refresh and first open on the Saved Taskers screen.
  ///
  /// Every open reads afresh: the list is only as good as its last read, and
  /// this is also what finally drops the rows unhearted since then.
  Future<void> refreshSavedTaskers() async {
    if (_savedLoading) return;
    _savedLoading = true;
    notifyListeners();
    final bool ok = await refreshFavorites();
    _savedLoading = false;
    notifyListeners();
    // An empty screen shows its own error state; a list the user is already
    // looking at stays put, and only then is a toast the way to say so.
    if (!ok && _savedTaskers.isNotEmpty) {
      _showError(appText.errCouldNotRefreshSaved);
    }
  }

  /// The next page, for the Saved Taskers screen as it scrolls to the end.
  Future<void> loadMoreSavedTaskers() async {
    if (!savedHasMore || _savedLoadingMore || _savedLoading || !readsAccount) {
      return;
    }
    _savedLoadingMore = true;
    notifyListeners();
    try {
      final PagedResponse<Tasker> page = await _favorites.favorites(
        page: _savedPage + 1,
        limit: FavoritesService.maxPageSize,
      );
      // Saving someone shifts every later row down a place, so the next page
      // can repeat the last one of this page. Each tasker is listed once.
      final Set<String> listed = {for (final Tasker t in _savedTaskers) t.id};
      _savedTaskers = [
        ..._savedTaskers,
        for (final Tasker tasker in page.items)
          if (!listed.contains(tasker.id)) tasker,
      ];
      _favoriteIds = {
        ..._favoriteIds,
        for (final Tasker tasker in page.items) tasker.id,
      };
      _savedPage = page.page;
      _savedTotalPages = page.totalPages;
      _savedTotal = page.totalItems;
      // A saved tasker from beyond the first page may be on screen elsewhere,
      // drawn with an empty heart until now.
      _restampFavorites();
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadMoreSaved);
    } finally {
      _savedLoadingMore = false;
      notifyListeners();
    }
  }

  /// Read once per Home load.
  ///
  /// A failure here is logged rather than shown: everything it fills has a
  /// local fallback — the cached greeting name, the Wallet tab's balance, the
  /// Tasks tab's derived tiles — so the dashboard still renders correctly, and
  /// a toast would be complaining about something the user cannot see.
  Future<void> _loadOverview() async {
    // The greeting, the balance and the stat tiles all belong to a person.
    // [readsAccount] is the one place that decides whether there is one.
    if (!readsAccount) {
      _overview = null;
      // Resolved, not pending: there is deliberately nothing to fetch. Leaving
      // this false is the same forever-shimmer the `finally` below exists to
      // prevent — the header would spin on a call that is never made.
      _overviewLoaded = true;
      return;
    }
    try {
      _overview = await _dashboard.overview();
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_loadOverview | catch | HomeViewModel',
      );
      _overview = null;
    } finally {
      // Loaded either way: a failed call has to stop the shimmer, or the
      // header spins forever on an endpoint that is never going to answer.
      _overviewLoaded = true;
    }
  }

  /// Read once per Home load, and again whenever the Saved Taskers screen is
  /// opened or pulled. Returns whether the read succeeded.
  ///
  /// A failure is logged rather than shown: on Home the hearts and the rail
  /// are extras, not something to interrupt the dashboard for. What was
  /// already loaded is kept, so a failed refresh cannot empty a list the user
  /// is looking at.
  Future<bool> _loadFavorites() async {
    // A guest has no hearts, and asking for them is a 401 for an empty list.
    if (!readsAccount) {
      // A growable set, not `const {}`: the heart writes into this, and a
      // guest who taps one signs in at the gate and lands straight in
      // [toggleFavorite]. A const set there threw "Cannot change an
      // unmodifiable set".
      _favoriteIds = <String>{};
      _savedTaskers = const [];
      _savedTotal = 0;
      _savedPage = 0;
      _savedTotalPages = 1;
      _savedFailed = false;
      _savedLoaded = true;
      _favoritesWithoutAccount = true;
      return true;
    }
    _favoritesWithoutAccount = false;
    try {
      final PagedResponse<Tasker> page = await _favorites.favorites(
        limit: FavoritesService.maxPageSize,
      );
      _savedTaskers = page.items;
      _savedTotal = page.totalItems;
      _savedPage = page.page;
      _savedTotalPages = page.totalPages;
      _favoriteIds = {for (final Tasker tasker in page.items) tasker.id};
      _savedFailed = false;
      return true;
    } catch (e) {
      log(
        ApiError.from(e).displayMessage,
        name: '_loadFavorites | catch | HomeViewModel',
      );
      _savedFailed = true;
      return false;
    } finally {
      _savedLoaded = true;
    }
  }

  /// Stamps the saved state onto a freshly fetched page, so a tasker the user
  /// hearted last week comes back hearted.
  List<Tasker> _withFavorites(List<Tasker> taskers) => [
    for (final Tasker tasker in taskers)
      tasker.isFavorite || _favoriteIds.contains(tasker.id)
          ? tasker.copyWith(isFavorite: true)
          : tasker,
  ];

  void _restampFavorites() {
    _categoryResults = _withFavorites(_categoryResults);
    _featuredTaskers = _withFavorites(_featuredTaskers);
    if (_profileTasker != null) {
      _profileTasker = _withFavorites([_profileTasker!]).single;
    }
  }

  /// Optimistic: the heart flips immediately and the call to persist it
  /// catches up. A failure puts it back and says so, rather than leaving the
  /// user looking at a heart the server never recorded.
  ///
  /// One tasker can be on screen in four places at once (featured list,
  /// category results, open profile, saved list); flipping it here keeps all
  /// of them in agreement — the payoff of sharing one view model.
  Future<void> toggleFavorite(Tasker tasker) async {
    final bool saving = !tasker.isFavorite;
    _applyFavorite(tasker, saving);
    try {
      if (saving) {
        await _favorites.add(tasker.id);
      } else {
        await _favorites.remove(tasker.id);
      }
    } catch (e) {
      _applyFavorite(tasker, !saving);
      _showApiError(
        e,
        saving
            ? appText.errCouldNotSaveTasker
            : appText.errCouldNotRemoveTasker,
      );
    }
  }

  void _applyFavorite(Tasker tasker, bool saved) {
    final String taskerId = tasker.id;
    final bool wasSaved = _favoriteIds.contains(taskerId);
    // Replaced rather than edited in place, so it cannot matter where the set
    // came from — a service returning `Set.unmodifiable`, a `const {}` — the
    // heart still flips.
    //
    // Spelled out rather than `{...ids}..remove(id)`: a cascade binds looser
    // than `?:`, so that form removed the id on *both* branches — hearting a
    // tasker added them and took them straight back out of this set.
    _favoriteIds = saved
        ? {..._favoriteIds, taskerId}
        : {
            for (final String id in _favoriteIds)
              if (id != taskerId) id,
          };
    if (saved != wasSaved) _savedTotal += saved ? 1 : -1;

    Tasker flip(Tasker t) =>
        t.id == taskerId ? t.copyWith(isFavorite: saved) : t;
    _categoryResults = _categoryResults.map(flip).toList();
    _featuredTaskers = _featuredTaskers.map(flip).toList();
    if (_profileTasker != null) _profileTasker = flip(_profileTasker!);
    // Unhearted rows stay on the saved list (see [savedTaskers]); a newly
    // hearted tasker goes to the top, where the rail on Home shows them at
    // once rather than after the next reload.
    _savedTaskers = _savedTaskers.map(flip).toList();
    if (saved && !_savedTaskers.any((t) => t.id == taskerId)) {
      _savedTaskers = [tasker.copyWith(isFavorite: true), ..._savedTaskers];
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Tasker profile: the tasker arrives from the previous screen so the header
  // can paint immediately, and `GET /api/taskers/:id` fills in what the list
  // payload does not carry (the trades, the long bio, the skills) while
  // `GET /api/taskers/:id/reviews` fills the block underneath.

  Tasker? _profileTasker;
  Tasker? get profileTasker => _profileTasker;

  /// True while the profile call is in flight. The header is already drawn
  /// from the card the user tapped, so this only skeletons the parts that are
  /// still missing.
  bool _profileLoading = true;
  bool get profileLoading => _profileLoading;

  bool _reviewsLoading = true;
  bool get reviewsLoading => _reviewsLoading;

  List<TaskerReview> _reviews = const [];
  List<TaskerReview> get reviews => _reviews;

  double _averageRating = 0;

  /// The average the reviews endpoint reports, which is authoritative — the
  /// profile's own `rating` can lag it.
  double get averageRating =>
      _averageRating > 0 ? _averageRating : (_profileTasker?.rating ?? 0);

  int _reviewCount = 0;

  /// How many reviews there are in total, not how many were fetched.
  int get reviewCount =>
      _reviewCount > 0 ? _reviewCount : (_profileTasker?.reviewCount ?? 0);

  /// Called from the profile screen's `initState` — same synchronous-set,
  /// deferred-fetch shape as [openCategory].
  void openProfile(Tasker tasker) {
    _profileTasker = tasker;
    _reviews = const [];
    _averageRating = 0;
    _reviewCount = 0;
    _profileLoading = true;
    _reviewsLoading = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => loadProfile());
  }

  Future<void> loadProfile() async {
    final Tasker? tasker = _profileTasker;
    if (tasker == null) return;

    _profileLoading = true;
    _reviewsLoading = true;
    notifyListeners();

    // Two independent calls: a profile without reviews is still worth showing,
    // and reviews without the profile detail would leave the header stale.
    try {
      final Tasker detail = await _taskerApi.tasker(
        tasker.id,
        serviceSlug: _query.serviceSlug.isEmpty
            ? tasker.serviceSlug
            : _query.serviceSlug,
      );
      _profileTasker = tasker.mergeDetail(detail);
    } catch (e) {
      _showApiError(e, appText.errCouldNotLoadTasker);
    } finally {
      _profileLoading = false;
      notifyListeners();
    }

    await loadReviews();
  }

  Future<void> loadReviews() async {
    final Tasker? tasker = _profileTasker;
    if (tasker == null) return;
    try {
      _reviewsLoading = true;
      notifyListeners();
      final TaskerReviewPage page = await _taskerApi.reviews(tasker.id);
      _reviews = page.reviews;
      _averageRating = page.averageRating;
      _reviewCount = page.totalItems;
    } catch (e) {
      _reviews = const [];
      _showApiError(e, appText.errCouldNotLoadReviews);
    } finally {
      _reviewsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() => loadProfile();

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }
}
