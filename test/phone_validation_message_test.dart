// A rejected phone number at sign-up: a sentence the customer can act on,
// shown in full, and cleared when they change the country.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Authentications/signup/model/signup_request.dart';
import 'package:latache/Authentications/signup/screen/Registration.dart';
import 'package:latache/Authentications/signup/view_model/signup_view_model.dart';
import 'package:latache/Navigation/Navigation_service.dart';
import 'package:latache/Utils/textfield.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:latache/locator.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _friendly = 'Enter a valid phone number for the selected country.';
const String _technical =
    'phoneNumber is not a valid number for the given phoneCountryCode';

/// Answers every sign-up the way the API does for a bad number.
class _RejectingSignup extends SignUpViewModel {
  final List<SignupRequest> requests = [];

  @override
  Map<String, String> get fieldErrors => const {'phoneNumber': _friendly};

  @override
  Future<void> doSignup({required SignupRequest request}) async {
    requests.add(request);
    homeView.onError(errorMsg: _friendly);
  }
}

void main() {
  group('the API\'s wording', () {
    ApiError parse(String field, String message) => ApiError.fromJson({
      'statusCode': 400,
      'code': 'VALIDATION_ERROR',
      'message': 'Validation failed',
      'errors': [
        {
          'field': field,
          'messages': [message],
        },
      ],
    });

    test('a number wrong for its country reads as a sentence', () {
      final ApiError error = parse('phoneNumber', _technical);
      expect(error.fieldErrors['phoneNumber'], [_friendly]);
      expect(error.displayMessage, _friendly);
    });

    test('a number of the wrong length reads the same', () {
      final ApiError error = parse(
        'phoneNumber',
        'phoneNumber must contain 6 to 24 digits',
      );
      expect(error.displayMessage, _friendly);
    });

    test('another complaint about the number is left as it is', () {
      expect(
        parse('phoneNumber', 'This number is already registered').displayMessage,
        'This number is already registered',
      );
    });

    test('other fields keep their own messages', () {
      expect(
        parse('email', 'email must be an email').displayMessage,
        'email must be an email',
      );
    });
  });

  testWidgets('a long error wraps in a narrow field instead of cutting off', (
    tester,
  ) async {
    final GlobalKey<FormState> form = GlobalKey<FormState>();
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 190,
              child: Form(
                key: form,
                child: AppTextField(
                  controller: controller,
                  hintText: 'Phone',
                  validator: (_) => _friendly,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    form.currentState!.validate();
    await tester.pumpAndSettle();

    final Text error = tester.widget<Text>(find.text(_friendly));
    expect(error.maxLines, 3);
    final RenderBox box = tester.renderObject(find.text(_friendly));
    expect(box.size.height, greaterThan(20), reason: 'it takes more than a line');
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing the country clears the error and allows a retry', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    if (!locator.isRegistered<NavigationService>()) {
      locator.registerLazySingleton<NavigationService>(NavigationService.new);
    }

    final _RejectingSignup model = _RejectingSignup();
    await tester.pumpWidget(
      ChangeNotifierProvider<SignUpViewModel>.value(
        value: model,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocale.supportedLocales,
          home: const Signup(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sara');
    await tester.enterText(fields.at(1), 'Idrissi');
    await tester.enterText(fields.at(2), 'sara@example.com');
    await tester.enterText(fields.at(3), '340266283');
    await tester.enterText(fields.at(4), 'Abcd@1234');
    await tester.enterText(fields.at(5), 'Abcd@1234');
    await tester.tap(
      find
          .descendant(
            of: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_TermsCheckbox',
            ),
            matching: find.byType(GestureDetector),
          )
          .first,
    );
    await tester.pump();

    await tester.tap(find.text('Create Account'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(model.requests, hasLength(1));
    expect(model.requests.single.toJson().containsKey('zipCode'), isFalse);
    expect(find.byType(TextFormField), findsNWidgets(6));
    expect(find.text(_friendly), findsWidgets);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Same number, different country: the old complaint no longer applies.
    await tester.tap(find.text('+212'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Algeria'));
    await tester.pumpAndSettle();
    expect(find.text(_friendly), findsNothing);

    await tester.tap(find.text('Create Account'));
    await tester.pump();
    expect(model.requests, hasLength(2));
    expect(model.requests.last.phoneCountryCode, '+213');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
