import 'package:latache/core/locale/app_text.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:latache/Authentications/base/contract.dart';
import 'package:latache/Home/model/user_location.dart';
import 'package:latache/services/location_service.dart';

/// Backs the location picker sheet: the search field, its suggestions and the
/// "use my current location" shortcut.
class LocationPickerViewModel extends ChangeNotifier {
  LocationPickerViewModel({LocationService? service})
    : _service = service ?? LocationService();

  final LocationService _service;
  late LocationPickerView _locationPickerView;

  final TextEditingController searchController = TextEditingController();

  Timer? _debounce;

  void init({required LocationPickerView locationPickerView}) {
    locationPickerView.setViewModel(this);
    _locationPickerView = locationPickerView;
  }

  bool get isConfigured => _service.isConfigured;

  bool _searching = false;
  bool get searching => _searching;

  /// Separate from [searching]: the sheet stays interactive while a suggestion
  /// or the device fix resolves, and only the tapped row shows progress.
  bool _resolving = false;
  bool get resolving => _resolving;

  List<UserLocation> _suggestions = const [];
  List<UserLocation> get suggestions => _suggestions;

  String _query = '';
  String get query => _query;

  bool get hasQuery => _query.trim().length >= 3;

  /// Typing fires a request per keystroke otherwise, which burns quota and
  /// races the results out of order.
  void onQueryChanged(String value) {
    _query = value;
    notifyListeners();
    _debounce?.cancel();
    if (!hasQuery) {
      _suggestions = const [];
      _searching = false;
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    if (!isConfigured) {
      _locationPickerView.showError(appText.errAddressSearchNotConfigured);
      return;
    }
    try {
      _searching = true;
      notifyListeners();
      final List<UserLocation> results = await _service.searchPlaces(_query);
      // A slow response for an older query must not overwrite the newer one.
      if (!hasQuery) return;
      _suggestions = results;
    } catch (e) {
      log(e.toString(), name: '_search | catch | LocationPickerViewModel');
      _locationPickerView.showError(appText.errCouldNotSearchAddress);
    } finally {
      _searching = false;
      notifyListeners();
    }
  }

  void clearQuery() {
    searchController.clear();
    onQueryChanged('');
  }

  /// Turns a tapped suggestion into a location with coordinates. Returns null
  /// only if the lookup throws, in which case the sheet stays open.
  Future<UserLocation?> select(UserLocation suggestion) async {
    try {
      _resolving = true;
      notifyListeners();
      return await _service.resolvePlace(suggestion);
    } catch (e) {
      log(e.toString(), name: 'select | catch | LocationPickerViewModel');
      _locationPickerView.showError(appText.errCouldNotOpenAddress);
      return null;
    } finally {
      _resolving = false;
      notifyListeners();
    }
  }

  /// Reads the device fix and reverse-geocodes it. Returns null when the user
  /// refuses permission or the service is off — [LocationUnavailable] already
  /// carries the message to show them.
  Future<UserLocation?> useCurrentLocation() async {
    try {
      _resolving = true;
      notifyListeners();
      return await _service.currentLocation();
    } on LocationUnavailable catch (e) {
      _locationPickerView.showError(e.message);
      return null;
    } catch (e) {
      log(
        e.toString(),
        name: 'useCurrentLocation | catch | LocationPickerViewModel',
      );
      _locationPickerView.showError(appText.errCouldNotReadLocation);
      return null;
    } finally {
      _resolving = false;
      notifyListeners();
    }
  }

  /// The place where the customer left the pin. Never fails: with no address
  /// to be had, the spot is still kept by its coordinates, which is what the
  /// tasker is sent to.
  Future<UserLocation> pinnedAt(double latitude, double longitude) async {
    try {
      return await _service.locationAt(latitude, longitude);
    } catch (e) {
      log(e.toString(), name: 'pinnedAt | catch | LocationPickerViewModel');
      return UserLocation(
        label: appText.locationMapPinned,
        address:
            '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
        latitude: latitude,
        longitude: longitude,
      );
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}
