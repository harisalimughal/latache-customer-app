// The review opens by itself once per finished job, never again after.

import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/review_prompt.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a job claims its review prompt once', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await ReviewPrompt.claim('900'), isTrue);
    expect(await ReviewPrompt.claim('900'), isFalse);
    expect(await ReviewPrompt.claim('901'), isTrue);
  });

  test('a job prompted in an earlier session is not prompted again', () async {
    SharedPreferences.setMockInitialValues({'review_prompted_902': true});
    expect(await ReviewPrompt.claim('902'), isFalse);
  });
}
