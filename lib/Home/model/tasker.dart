import 'package:flutter/foundation.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker_service.dart';
import 'package:latache/sdk/network/utils/paged_response.dart';

/// Where a tasker works from, as `location` inside the tasker payloads.
@immutable
class TaskerLocation {
  const TaskerLocation({
    this.latitude,
    this.longitude,
    this.city = '',
    this.area = '',
    this.serviceRadiusKm = 0,
  });

  final double? latitude;
  final double? longitude;
  final String city;
  final String area;

  /// How far this tasker is willing to travel. Shown on the profile so the
  /// user can tell "nearby" from "will come to you".
  final double serviceRadiusKm;

  /// "Maarif, Casablanca" — the finer half first, and never a stray comma when
  /// only one of the two was sent.
  String get displayName =>
      [area, city].where((part) => part.trim().isNotEmpty).join(', ');

  static const TaskerLocation empty = TaskerLocation();

  factory TaskerLocation.fromJson(Map<String, dynamic> json) => TaskerLocation(
    latitude: json.containsKey('lat') ? asDouble(json['lat']) : null,
    longitude: json.containsKey('lng') ? asDouble(json['lng']) : null,
    city: asText(json['city']),
    area: asText(json['area']),
    serviceRadiusKm: asDouble(json['serviceRadiusKm']),
  );

  static TaskerLocation read(Object? value) => value is Map
      ? TaskerLocation.fromJson(Map<String, dynamic>.from(value))
      : empty;
}

/// The marketplace tier behind the gold badge: `{"code": "gold", "name":
/// "Gold", "rank": 2}`.
@immutable
class EliteTier {
  const EliteTier({this.code = '', this.name = '', this.rank = 0});

  final String code;
  final String name;
  final int rank;

  bool get isEmpty => code.isEmpty && name.isEmpty;

  /// What the badge reads. The API sends `name` on the profile but only `code`
  /// in the list, so the code is title-cased as a fallback rather than shown
  /// raw ("gold").
  String get label {
    if (name.isNotEmpty) return name;
    if (code.isEmpty) return 'Elite';
    return code[0].toUpperCase() + code.substring(1);
  }

  static const EliteTier none = EliteTier();

  factory EliteTier.fromJson(Map<String, dynamic> json) => EliteTier(
    code: asText(json['code']),
    name: asText(json['name']),
    rank: asInt(json['rank']),
  );

  static EliteTier read(Object? value) => value is Map
      ? EliteTier.fromJson(Map<String, dynamic>.from(value))
      : none;
}

/// A tasker, used by the Home tab list, the "Available Taskers" results, the
/// profile screen and every booking step after it.
///
/// Built from two endpoints that answer with the same shape at different
/// depths: `GET /api/taskers` fills the card fields, and `GET /api/taskers/:id`
/// adds [services], [aboutMe] and [skills]. Everything the list does not send
/// is optional, so a card maps cleanly and [mergeDetail] can enrich the same
/// tasker once the profile call lands.
@immutable
class Tasker {
  const Tasker({
    required this.id,
    required this.name,
    required this.profession,
    required this.photoUrl,
    required this.rating,
    required this.jobsDone,
    required this.distanceKm,
    required this.hourlyRate,
    this.isElite = false,
    this.title = '',
    this.reviewCount = 0,
    this.availability = '',
    this.experienceYears = 0,
    this.about = '',
    this.skills = const <String>[],
    this.certifications = const <String>[],
    this.isFavorite = false,
    this.serviceSlug = '',
    this.services = const <TaskerService>[],
    this.workImages = const <String>[],
    this.vehicles = const <String>[],
    this.eliteTier = EliteTier.none,
    this.eliteBadgeVisible = false,
    this.elitePerks = const <String>[],
    this.location = TaskerLocation.empty,
    this.currency = Currency.fallback,
  });

  final String id;
  final String name;

  /// The trade under the name. Derived rather than sent: the API names the
  /// tasker's *services*, and the one matching [serviceSlug] is the trade this
  /// search found them for.
  final String profession;

  /// The API's `avatar`.
  final String photoUrl;
  final double rating;

  /// The API's `completedTasks`.
  final int jobsDone;
  final double distanceKm;

  /// The API's `pricePerHour`.
  final double hourlyRate;
  final bool isElite;

  /// Long-form job title shown on the profile ("Master Electrician"). Falls
  /// back to [profession] through [displayTitle] when the API omits it.
  final String title;

  /// The API's `reviewsCount` — how many of [jobsDone] left a written review.
  final int reviewCount;

  /// Next free slot, pre-formatted ("Today 3:00 PM"). Filled from the tasker's
  /// availability rather than the list payload, which does not carry one.
  final String availability;

  /// The API's `yearsOfExperience`.
  final int experienceYears;

  /// The API's `bio` in the list, replaced by the longer `aboutMe` on the
  /// profile when the backend sends one.
  final String about;
  final List<String> skills;

  /// Not part of the current backend contract — kept because the profile
  /// design has a Certifications block, and it renders only when filled.
  final List<String> certifications;

  /// Client-side only: whether the user has hearted this tasker. Seeded from
  /// `GET /api/favorites/taskers`.
  final bool isFavorite;

  /// Which trade this tasker was found under, and the trades they offer.
  final String serviceSlug;
  final List<TaskerService> services;

  /// Photos of past jobs, shown on the profile.
  final List<String> workImages;
  final List<String> vehicles;

  final EliteTier eliteTier;

  /// The backend decides whether the tier is advertised, so a tasker can be
  /// elite without the badge being shown.
  final bool eliteBadgeVisible;
  final List<String> elitePerks;

  final TaskerLocation location;

  /// What [hourlyRate] is quoted in, taken from the envelope the tasker
  /// arrived in.
  final Currency currency;

  /// Whether the gold badge is drawn: elite, and advertised as such.
  bool get showsEliteBadge => isElite && eliteBadgeVisible;

  String get displayTitle => title.isEmpty ? profession : title;

  String get rateLabel => currency.format(hourlyRate);

  /// The service this search was for, when the tasker offers it — the one
  /// whose rate and name head the profile.
  TaskerService? get primaryService {
    if (services.isEmpty) return null;
    for (final TaskerService service in services) {
      if (service.slug == serviceSlug) return service;
    }
    return services.first;
  }

  factory Tasker.fromJson(
    Map<String, dynamic> json, {
    Currency? currency,
    String? serviceSlug,
  }) {
    final List<TaskerService> services = TaskerService.listFrom(
      json['services'],
    );
    // `serviceSlug` on the payload is the tasker's own primary trade; the slug
    // passed in is the one the user searched for. The search wins, so the card
    // describes the tasker as what the user was looking for.
    final String slug = (serviceSlug == null || serviceSlug.isEmpty)
        ? asText(json['serviceSlug'])
        : serviceSlug;
    final String aboutMe = asText(json['aboutMe']);
    final String bio = asText(json['bio']);

    return Tasker(
      id: asText(json['id']),
      name: asText(json['name']),
      profession: _professionFrom(services, slug, json),
      photoUrl: asText(json['avatar'] ?? json['profilePicture']),
      rating: asDouble(json['rating']),
      jobsDone: asInt(json['completedTasks']),
      distanceKm: asDouble(json['distanceKm']),
      hourlyRate: _rateFrom(services, slug, json),
      isElite: json['isElite'] == true,
      title: asText(json['title']),
      reviewCount: asInt(json['reviewsCount']),
      availability: asText(json['availability']),
      experienceYears: asInt(json['yearsOfExperience']),
      about: aboutMe.isEmpty ? bio : aboutMe,
      skills: asStringList(json['skills']),
      certifications: asStringList(json['certifications']),
      isFavorite: json['isFavorite'] == true,
      serviceSlug: slug,
      services: services,
      workImages: asStringList(json['workImages']),
      vehicles: asStringList(json['vehicles']),
      eliteTier: EliteTier.read(json['eliteTier']),
      // Honoured wherever the backend sends it, so an elite tasker it does not
      // want advertised is not badged. `GET /api/favorites/taskers` sends only
      // `isElite`, with no flag to honour, and there `isElite` is the whole
      // answer — without this, every elite saved tasker lost their badge.
      eliteBadgeVisible: json.containsKey('eliteProfileBadgeVisible')
          ? json['eliteProfileBadgeVisible'] == true
          : json['isElite'] == true,
      elitePerks: asStringList(json['elitePerks']),
      location: TaskerLocation.read(json['location']),
      currency: currency ?? Currency.read(json['currency']),
    );
  }

  /// The trade line under the name: the searched-for service by preference,
  /// then the tasker's first, then the slug read back as words
  /// ("ceiling-fan-installation" → "Ceiling Fan Installation") so the card is
  /// never left blank.
  static String _professionFrom(
    List<TaskerService> services,
    String slug,
    Map<String, dynamic> json,
  ) {
    for (final TaskerService service in services) {
      if (service.slug == slug && service.name.isNotEmpty) return service.name;
    }
    if (services.isNotEmpty && services.first.name.isNotEmpty) {
      return services.first.name;
    }
    return humanizeSlug(slug);
  }

  /// The rate quoted for the trade being searched, falling back to the
  /// tasker's headline `pricePerHour`, then to their first priced service.
  ///
  /// The last step is for payloads that carry neither a slug nor a headline
  /// rate — `GET /api/favorites/taskers` sends only the services with their
  /// rates — where the card would otherwise print "$0" for someone who
  /// charges $18 an hour. It matches [_professionFrom], which already names
  /// the first service in that case, so the trade and its price agree.
  static double _rateFrom(
    List<TaskerService> services,
    String slug,
    Map<String, dynamic> json,
  ) {
    for (final TaskerService service in services) {
      if (service.slug == slug && service.hourlyRate > 0) {
        return service.hourlyRate;
      }
    }
    final double headline = asDouble(json['pricePerHour']);
    if (headline > 0) return headline;
    for (final TaskerService service in services) {
      if (service.hourlyRate > 0) return service.hourlyRate;
    }
    return 0;
  }

  /// "ceiling-fan-installation" → "Ceiling Fan Installation".
  static String humanizeSlug(String slug) {
    if (slug.isEmpty) return '';
    return slug
        .split(RegExp('[-_]+'))
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  /// Lays the profile payload over the card the user tapped.
  ///
  /// The list screens have already drawn this tasker, so the profile fills in
  /// what it alone knows without discarding what the list knew — the distance
  /// and the heart, neither of which `GET /api/taskers/:id` returns.
  Tasker mergeDetail(Tasker detail) => Tasker(
    id: detail.id.isEmpty ? id : detail.id,
    name: detail.name.isEmpty ? name : detail.name,
    profession: detail.profession.isEmpty ? profession : detail.profession,
    photoUrl: detail.photoUrl.isEmpty ? photoUrl : detail.photoUrl,
    rating: detail.rating == 0 ? rating : detail.rating,
    jobsDone: detail.jobsDone == 0 ? jobsDone : detail.jobsDone,
    // The detail endpoint has no idea where the user is standing, so the
    // distance the search computed is the only one there is.
    distanceKm: detail.distanceKm == 0 ? distanceKm : detail.distanceKm,
    hourlyRate: detail.hourlyRate == 0 ? hourlyRate : detail.hourlyRate,
    isElite: detail.isElite,
    title: detail.title.isEmpty ? title : detail.title,
    reviewCount: detail.reviewCount == 0 ? reviewCount : detail.reviewCount,
    availability: detail.availability.isEmpty
        ? availability
        : detail.availability,
    experienceYears: detail.experienceYears == 0
        ? experienceYears
        : detail.experienceYears,
    about: detail.about.isEmpty ? about : detail.about,
    skills: detail.skills.isEmpty ? skills : detail.skills,
    certifications: detail.certifications.isEmpty
        ? certifications
        : detail.certifications,
    // Favourites are their own endpoint; the profile payload never mentions
    // them, so the heart the user is looking at stays as it was.
    isFavorite: isFavorite,
    serviceSlug: detail.serviceSlug.isEmpty ? serviceSlug : detail.serviceSlug,
    services: detail.services.isEmpty ? services : detail.services,
    workImages: detail.workImages.isEmpty ? workImages : detail.workImages,
    vehicles: detail.vehicles.isEmpty ? vehicles : detail.vehicles,
    eliteTier: detail.eliteTier.isEmpty ? eliteTier : detail.eliteTier,
    eliteBadgeVisible: detail.eliteBadgeVisible,
    elitePerks: detail.elitePerks.isEmpty ? elitePerks : detail.elitePerks,
    location: detail.location.city.isEmpty && detail.location.area.isEmpty
        ? location
        : detail.location,
    currency: detail.currency,
  );

  /// Only the fields the UI can change on its own are worth copying; the rest
  /// come back from the API on the next fetch.
  Tasker copyWith({bool? isFavorite, String? availability}) => Tasker(
    id: id,
    name: name,
    profession: profession,
    photoUrl: photoUrl,
    rating: rating,
    jobsDone: jobsDone,
    distanceKm: distanceKm,
    hourlyRate: hourlyRate,
    isElite: isElite,
    title: title,
    reviewCount: reviewCount,
    availability: availability ?? this.availability,
    experienceYears: experienceYears,
    about: about,
    skills: skills,
    certifications: certifications,
    isFavorite: isFavorite ?? this.isFavorite,
    serviceSlug: serviceSlug,
    services: services,
    workImages: workImages,
    vehicles: vehicles,
    eliteTier: eliteTier,
    eliteBadgeVisible: eliteBadgeVisible,
    elitePerks: elitePerks,
    location: location,
    currency: currency,
  );

  /// Fallback for the avatar when [photoUrl] is empty or fails to load.
  /// "Marcus" out of "Marcus Johnson" — for copy that speaks of the person
  /// rather than the record ("Marcus removed from saved").
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
