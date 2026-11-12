import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which finished jobs have already offered their review by
/// themselves, so the review opens once when a job ends and not on every
/// later visit (the review stays a tap away on the job).
class ReviewPrompt {
  ReviewPrompt._();

  static String _key(String bookingId) => 'review_prompted_$bookingId';

  /// Shown this session, for when storage is unavailable.
  static final Set<String> _shown = {};

  /// Whether the review for [bookingId] still has to open by itself. Marks it
  /// as opened, so only the first caller gets true.
  static Future<bool> claim(String bookingId) async {
    if (bookingId.isEmpty || !_shown.add(bookingId)) return false;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_key(bookingId)) ?? false) return false;
      await prefs.setBool(_key(bookingId), true);
      return true;
    } catch (_) {
      // No storage (tests, a broken device store): do not pop anything up.
      return false;
    }
  }
}
