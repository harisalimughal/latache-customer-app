import 'package:intl/intl.dart';
import 'package:latache/Tasker/model/booking.dart';

/// A row in the "Previously Hired" card.
///
/// Derived from the history bucket rather than fetched: the taskers you have
/// worked with are exactly the counterparties on your finished bookings, so a
/// separate endpoint would only be a second source of the same truth.
class PreviousTasker {
  const PreviousTasker({
    required this.id,
    required this.name,
    required this.profession,
    required this.hiredOn,
    this.photoUrl = '',
  });

  final String id;
  final String name;

  /// The chip on the right of the row: "Electrician", "Plumber", …
  final String profession;
  final DateTime hiredOn;
  final String photoUrl;

  /// The chip on the right names the trade they did *this* job under, which
  /// is what the user remembers them for.
  factory PreviousTasker.fromBooking(Booking booking) => PreviousTasker(
    id: booking.counterparty.id,
    name: booking.counterparty.name,
    profession: booking.serviceName,
    hiredOn: booking.scheduledAt,
    photoUrl: booking.counterparty.photoUrl,
  );

  /// "01/02/2025 · Saturday"
  String get formattedHiredOn =>
      '${DateFormat('dd/MM/yyyy').format(hiredOn)} · '
      '${DateFormat('EEEE').format(hiredOn)}';

  /// Fallback for the avatar when [photoUrl] is empty or fails to load.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
