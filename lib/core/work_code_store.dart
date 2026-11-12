import 'package:latache/Tasker/model/task_live.dart';

/// The start and completion codes the customer has been given, kept while they
/// are still good.
///
/// The backend returns a code only once, when it is issued, and keeps nothing
/// but a hash of it. Asking for another one cancels the first. So a customer who
/// leaves the task screen and comes back must see the same code, not be sent to
/// ask for a new one that stops the tasker from using the old one.
///
/// Kept for the life of the app; a code is good for minutes, not days.
class WorkCodeStore {
  WorkCodeStore._();

  static final WorkCodeStore shared = WorkCodeStore._();

  final Map<String, WorkCode> _codes = {};

  static String _key(String bookingId, WorkCodePurpose purpose) => '$bookingId:${purpose.name}';

  void save(String bookingId, WorkCode code) => _codes[_key(bookingId, code.purpose)] = code;

  /// The code issued for [bookingId], or null when there is none or it has run out.
  WorkCode? read(String bookingId, WorkCodePurpose purpose, {DateTime? now}) {
    final String key = _key(bookingId, purpose);
    final WorkCode? code = _codes[key];
    if (code == null) return null;
    if (code.isExpiredAt(now ?? DateTime.now())) {
      _codes.remove(key);
      return null;
    }
    return code;
  }

  /// The code was used, or the server no longer has it.
  void forget(String bookingId, WorkCodePurpose purpose) => _codes.remove(_key(bookingId, purpose));

  /// For tests, and for signing out.
  void clear() => _codes.clear();
}
