import 'package:latache/core/locale/app_text.dart';

import 'dart:developer';

import 'package:latache/Profile/model/saved_address.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';
import 'package:latache/sdk/patterns/interface/iDio.dart';

/// The fields `POST /api/addresses` and `PATCH /api/addresses/:id` accept.
///
/// One request model serves both: the POST sends everything it was given, and
/// the PATCH sends only the fields that were named, so renaming an address
/// does not restate — or accidentally clear — its coordinates.
class AddressRequest {
  const AddressRequest({
    this.label,
    this.isDefault,
    this.address,
    this.city,
    this.area,
    this.latitude,
    this.longitude,
  });

  final String? label;
  final bool? isDefault;
  final String? address;
  final String? city;
  final String? area;
  final double? latitude;
  final double? longitude;

  /// A field the caller did not name is left out entirely — on a PATCH an
  /// empty string would clear it, and on a POST it would store a blank line.
  Map<String, dynamic> toJson() => {
    if (label != null) 'label': label,
    if (isDefault != null) 'isDefault': isDefault,
    if (address != null) 'address': address,
    if (city != null) 'city': city,
    if (area != null) 'area': area,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };

  bool get isEmpty => toJson().isEmpty;
}

/// The customer's saved addresses: listing them, adding one, editing one and
/// removing it.
///
/// They are read by the Saved Addresses screen and by the Profile tab's
/// address count, and the default one seeds the app-wide service location.
class AddressesService {
  AddressesService(this._dio);

  final IDio _dio;

  /// `GET /api/addresses` — one page of the customer's addresses.
  ///
  /// The default leads the list, which is what the screen highlights and what
  /// the booking form pre-selects.
  Future<PagedResponse<SavedAddress>> addresses({
    int page = 1,
    int limit = ADDRESSES_PAGE_LIMIT,
  }) async {
    final Map<String, dynamic> query = {'page': page, 'limit': limit};
    log('query....$query', name: 'addresses | AddressesService');

    dynamic result;
    try {
      result = await _dio.iGet(ADDRESSES, queryParameters: query);
    } catch (e) {
      throw _failed(e, 'addresses');
    }

    // The envelope is the usual `{items, page, …}`, but a backend that answers
    // with a bare array is read too rather than being called malformed.
    if (result is List) {
      return PagedResponse<SavedAddress>(
        items: _readAll(result),
        page: 1,
        totalItems: result.length,
      );
    }
    if (result is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }

    final PagedResponse<SavedAddress> paged = PagedResponse.fromJson(
      Map<String, dynamic>.from(result),
      SavedAddress.fromJson,
    );
    return PagedResponse<SavedAddress>(
      items: _defaultFirst(paged.items),
      page: paged.page,
      limit: paged.limit,
      totalItems: paged.totalItems,
      totalPages: paged.totalPages,
    );
  }

  /// `POST /api/addresses` — answers with the address as stored.
  ///
  /// [request] must carry at least a street line: an address the tasker cannot
  /// navigate to is not worth saving, and the backend rejects it anyway.
  Future<SavedAddress> create(AddressRequest request) async {
    final Map<String, dynamic> body = request.toJson();
    if ((request.address ?? '').trim().isEmpty) {
      throw ApiError(message: appText.errAddressNeedsStreet);
    }
    log('body....$body', name: 'create | AddressesService');

    dynamic result;
    try {
      result = await _dio.iPost(ADDRESSES, data: body);
    } catch (e) {
      throw _failed(e, 'create');
    }
    return _readOne(result);
  }

  /// `PATCH /api/addresses/:id` — answers with the updated address.
  ///
  /// This is also how an address becomes the default: `isDefault: true`. The
  /// backend clears the flag on whichever address held it, so the client only
  /// has to send the one being promoted.
  Future<SavedAddress> update(String id, AddressRequest request) async {
    if (request.isEmpty) {
      throw ApiError(message: appText.errNothingToSave);
    }
    log('body....${request.toJson()}', name: 'update | AddressesService');

    dynamic result;
    try {
      result = await _dio.iPatch(addressById(id), data: request.toJson());
    } catch (e) {
      throw _failed(e, 'update');
    }
    return _readOne(result);
  }

  /// `DELETE /api/addresses/:id`.
  ///
  /// The response is `{deleted, id}`; nothing reads it, so a body that says
  /// anything else is not an error the user needs to hear about.
  Future<void> remove(String id) async {
    try {
      await _dio.iDelete(addressById(id));
    } catch (e) {
      throw _failed(e, 'remove');
    }
  }

  SavedAddress _readOne(Object? result) {
    // Some write endpoints wrap the row in `{data: …}`; both shapes are read
    // so the app does not depend on which one this route settled on.
    final Object? row = result is Map && result['data'] is Map
        ? result['data']
        : result;
    if (row is! Map) {
      throw ApiError(message: appText.errUnexpectedResponse);
    }
    return SavedAddress.fromJson(Map<String, dynamic>.from(row));
  }

  /// Anything that is not a JSON object is skipped rather than throwing, so
  /// one malformed row cannot empty the list.
  List<SavedAddress> _readAll(List<Object?> rows) => _defaultFirst([
    for (final Object? entry in rows)
      if (entry is Map) SavedAddress.fromJson(Map<String, dynamic>.from(entry)),
  ]);

  /// The user's nominated address leads the list, which is what the screen
  /// shows first and what the booking form pre-selects.
  List<SavedAddress> _defaultFirst(List<SavedAddress> addresses) {
    final List<SavedAddress> sorted = [...addresses];
    sorted.sort((a, b) {
      if (a.isDefault == b.isDefault) return 0;
      return a.isDefault ? -1 : 1;
    });
    return sorted;
  }

  ApiError _failed(Object error, String tag) {
    final ApiError apiError = ApiError.from(error);
    log(
      'failed....${apiError.statusCode} ${apiError.displayMessage}',
      name: '$tag | catch | AddressesService',
    );
    return apiError;
  }
}
