import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/core/locale/app_locale.dart';
import 'package:latache/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latache/Home/view/available_taskers_screen.dart';
import 'package:latache/Home/view/home_screen.dart';
import 'package:latache/Home/view_model/home_view_model.dart';
import 'package:latache/Profile/view/personal_information_screen.dart';
import 'package:latache/Profile/view_model/profile_view_model.dart';
import 'package:latache/Utils/photo_picker.dart';
import 'package:latache/Tasker/view_model/tasker_view_model.dart';
import 'package:latache/core/session.dart';
import 'package:latache/sdk/network/utils/api_error.dart';
import 'package:latache/sdk/network/utils/config.dart';
import 'package:latache/services/uploads_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/api_fixtures.dart';
import 'support/fake_dio.dart';

/// A real 1×1 PNG, so the avatar's preview can actually decode it.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

const String _newPhoto =
    'https://res.cloudinary.com/demo/image/upload/v1/latache/customer-profiles/customer/12/new.webp';

/// `POST /api/uploads/single`, as documented.
const Map<String, dynamic> _uploadBody = {
  'success': true,
  'data': {
    'publicId': 'latache/customer-profiles/customer/12/new',
    'secureUrl': _newPhoto,
    'resourceType': 'image',
    'bytes': 165238,
    'folder': 'customer-profiles',
  },
  'message': 'File uploaded successfully.',
};

/// What `PATCH /api/auth/me` answers once the photo is on the account.
Map<String, dynamic> _meWithPhoto(String url) {
  final Map<String, dynamic> user = Map<String, dynamic>.from(
    (authMeBody['data'] as Map)['user'] as Map,
  )..['profilePicture'] = url;
  return {
    ...authMeBody,
    'data': {...(authMeBody['data'] as Map<String, dynamic>), 'user': user},
  };
}

Widget _host(
  Widget child, {
  HomeViewModel? home,
  ProfileViewModel? profile,
  SessionViewModel? session,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider<HomeViewModel>(
      create: (_) => home ?? homeModel(homeDio()),
    ),
    ChangeNotifierProvider<ProfileViewModel>(
      create: (_) => profile ?? profileModel(homeDio()),
    ),
    ChangeNotifierProvider<SessionViewModel>(
      create: (_) => session ?? memberSession(homeDio()),
    ),
    ChangeNotifierProvider<TaskerViewModel>(
      create: (_) => taskerModel(homeDio()),
    ),
    ChangeNotifierProvider(create: (_) => walletModel(homeDio())),
    ChangeNotifierProvider(create: (_) => chatModel(homeDio())),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supportedLocales,
    home: child,
  ),
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('UploadsService', () {
    test(
      'sends the file and its folder as multipart, reads back the URL',
      () async {
        final FakeDio dio = FakeDio(postRoutes: {UPLOADS_SINGLE: _uploadBody});

        final UploadedFile file = await UploadsService(dio).uploadSingle(
          bytes: _png,
          filename: 'me.jpg',
          mimeType: 'image/jpeg',
          folder: UploadFolder.customerProfiles,
        );

        expect(file.secureUrl, _newPhoto);
        final FormData form = dio.postBodies[UPLOADS_SINGLE] as FormData;
        expect(
          {for (final f in form.fields) f.key: f.value},
          {'folder': 'customer-profiles'},
        );
        final MultipartFile part = form.files.single.value;
        expect(form.files.single.key, 'file');
        expect(part.filename, 'me.jpg');
        // The backend checks the type against what the folder allows.
        expect(part.contentType?.mimeType, 'image/jpeg');
        expect(part.length, _png.length);
      },
    );

    for (final (int status, String says) in [
      (413, 'too large'),
      (415, 'not supported'),
    ]) {
      test('a $status is explained in plain words', () async {
        final FakeDio dio = FakeDio(
          postRoutes: {
            UPLOADS_SINGLE: FakeDio.notFound(UPLOADS_SINGLE, status: status),
          },
        );
        await expectLater(
          UploadsService(dio).uploadSingle(
            bytes: _png,
            filename: 'me.jpg',
            mimeType: 'image/jpeg',
            folder: UploadFolder.customerProfiles,
          ),
          throwsA(
            isA<ApiError>().having((e) => e.message, 'message', contains(says)),
          ),
        );
      });
    }

    test('an answer with no URL is a failure, not a blank photo', () async {
      final FakeDio dio = FakeDio(
        postRoutes: {
          UPLOADS_SINGLE: {'success': true, 'data': <String, dynamic>{}},
        },
      );
      await expectLater(
        UploadsService(dio).uploadSingle(
          bytes: _png,
          filename: 'me.jpg',
          mimeType: 'image/jpeg',
          folder: UploadFolder.customerProfiles,
        ),
        throwsA(isA<ApiError>()),
      );
    });

    test('an empty file never reaches the network', () async {
      final FakeDio dio = FakeDio();
      await expectLater(
        UploadsService(dio).uploadSingle(
          bytes: const [],
          filename: 'me.jpg',
          mimeType: 'image/jpeg',
          folder: UploadFolder.customerProfiles,
        ),
        throwsA(isA<ApiError>()),
      );
      expect(dio.posts, isEmpty);
    });
  });

  group('mimeTypeFor', () {
    test('reads the type from the file name', () {
      expect(mimeTypeFor('a.PNG'), 'image/png');
      expect(mimeTypeFor('a.webp'), 'image/webp');
      expect(mimeTypeFor('a.heic'), 'image/heic');
      expect(mimeTypeFor('a.jpg'), 'image/jpeg');
      expect(mimeTypeFor('no-extension'), 'image/jpeg');
    });
  });

  group('changing the profile photo', () {
    test('uploads, then puts the URL on the account — and only that', () async {
      final FakeDio dio = homeDio();
      dio.postRoutes[UPLOADS_SINGLE] = _uploadBody;
      dio.stub(AUTH_ME, _meWithPhoto(_newPhoto));
      final ProfileViewModel profile = profileModel(dio);

      final bool saved = await profile.changePhoto(
        bytes: _png,
        filename: 'me.jpg',
        mimeType: 'image/jpeg',
      );

      expect(saved, isTrue);
      expect(dio.posts, [UPLOADS_SINGLE]);
      // Just the photo: a half-edited form is not sent along with it.
      expect(dio.patchBodies[AUTH_ME], {'profilePicture': _newPhoto});
      expect(profile.profile.photoUrl, _newPhoto);
      expect(profile.uploadingPhoto, isFalse);
    });

    test('shows the picked photo while it uploads', () async {
      final FakeDio dio = homeDio()..delay = const Duration(milliseconds: 20);
      dio.postRoutes[UPLOADS_SINGLE] = _uploadBody;
      dio.stub(AUTH_ME, _meWithPhoto(_newPhoto));
      final ProfileViewModel profile = profileModel(dio);

      final Future<bool> saving = profile.changePhoto(
        bytes: _png,
        filename: 'me.jpg',
        mimeType: 'image/jpeg',
      );
      expect(profile.pendingPhoto, _png);
      expect(profile.uploadingPhoto, isTrue);

      await saving;
      expect(profile.pendingPhoto, isNull);
    });

    test('a failed upload leaves the old photo and saves nothing', () async {
      final FakeDio dio = homeDio();
      dio.postRoutes[UPLOADS_SINGLE] = FakeDio.notFound(
        UPLOADS_SINGLE,
        status: 413,
      );
      final ProfileViewModel profile = profileModel(dio);
      await profile.load();
      final String before = profile.profile.photoUrl;

      final bool saved = await profile.changePhoto(
        bytes: _png,
        filename: 'me.jpg',
        mimeType: 'image/jpeg',
      );

      expect(saved, isFalse);
      expect(dio.patches, isEmpty);
      expect(profile.profile.photoUrl, before);
      expect(profile.uploadingPhoto, isFalse);
    });

    testWidgets('Change Profile Photo picks, uploads and saves', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.postRoutes[UPLOADS_SINGLE] = _uploadBody;
      final ProfileViewModel profile = profileModel(dio);
      await profile.load();
      dio.stub(AUTH_ME, _meWithPhoto(_newPhoto));

      ImageSource? askedFor;
      await tester.pumpWidget(
        _host(
          PersonalInformationScreen(
            pickPhoto: (source) async {
              askedFor = source;
              return PickedPhoto(
                bytes: _png,
                filename: 'me.png',
                mimeType: 'image/png',
              );
            },
          ),
          profile: profile,
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('Change Profile Photo'));
      await tester.pumpAndSettle();
      expect(find.text('Take photo'), findsOneWidget);
      await tester.tap(find.text('Choose from library'));
      await _settle(tester);

      expect(askedFor, ImageSource.gallery);
      expect(dio.patchBodies[AUTH_ME], {'profilePicture': _newPhoto});
      expect(profile.profile.photoUrl, _newPhoto);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('the email shows but cannot be edited', (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      final ProfileViewModel profile = profileModel(dio);
      await profile.load();
      final String email = profile.profile.email;
      expect(email, isNotEmpty);

      await tester.pumpWidget(
        _host(const PersonalInformationScreen(), profile: profile),
      );
      await _settle(tester);

      final Finder field = find.widgetWithText(TextField, email);
      expect(tester.widget<TextField>(field).enabled, isFalse);
      expect(find.text("Your email address can't be changed."), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      // Tapping it opens no keyboard.
      await tester.tap(field, warnIfMissed: false);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(tester.takeException(), isNull);
    });

    test('a stored email that looks wrong cannot block saving', () async {
      final FakeDio dio = homeDio();
      final ProfileViewModel profile = profileModel(dio);
      await profile.load();
      profile.beginEdit();
      // The customer has no way to correct it here, so it must not be checked.
      profile.emailController.text = 'not-an-email';

      expect(await profile.saveProfile(), isTrue);
      final Map<String, dynamic> body =
          dio.patchBodies[AUTH_ME] as Map<String, dynamic>;
      expect(body.containsKey('email'), isFalse);
    });

    testWidgets('closing the picker changes nothing', (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      await tester.pumpWidget(
        _host(
          PersonalInformationScreen(pickPhoto: (_) async => null),
          profile: profileModel(dio),
        ),
      );
      await _settle(tester);

      await tester.tap(find.text('Change Profile Photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take photo'));
      await _settle(tester);

      expect(dio.posts, isNot(contains(UPLOADS_SINGLE)));
      expect(dio.patches, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('all taskers', () {
    test('Home asks for five featured taskers', () async {
      final FakeDio dio = homeDio();
      await homeModel(dio).load();

      final query = dio.gets.firstWhere((g) => g.url == TASKERS).query!;
      expect(query['limit'], HOME_FEATURED_LIMIT);
      expect(HOME_FEATURED_LIMIT, 5);
    });

    testWidgets('View All opens the whole directory, unfiltered by trade', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      await tester.pumpWidget(_host(const HomeScreen(), home: homeModel(dio)));
      await _settle(tester);

      // The page is taller than the test screen now, so scroll to the link.
      await tester.ensureVisible(find.text('View All'));
      await tester.pump();
      await tester.tap(find.text('View All'));
      await _settle(tester);

      expect(find.text('All Taskers'), findsOneWidget);
      final query = dio.gets.lastWhere((g) => g.url == TASKERS).query!;
      expect(query.containsKey('serviceSlug'), isFalse);
      expect(query['limit'], TASKER_PAGE_LIMIT);
      expect(query['page'], 1);
      expect(find.text('Marcus Jensen'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Home offers an unfinished booking back, and can drop it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
      SharedPreferences.setMockInitialValues({
        'user_id': '20',
        'booking_draft_20': jsonEncode({
          'tasker': {'id': '42', 'name': 'Marcus Jensen'},
          'serviceName': 'Electrician',
          'savedAt': DateTime.now().toIso8601String(),
          'date': DateTime(
            tomorrow.year,
            tomorrow.month,
            tomorrow.day,
          ).toIso8601String(),
          'timeLabel': '9:00 AM',
        }),
      });

      await tester.pumpWidget(
        _host(const HomeScreen(), home: homeModel(homeDio())),
      );
      await _settle(tester);
      expect(find.text('Continue your booking'), findsOneWidget);
      expect(find.text('Marcus Jensen · Electrician'), findsOneWidget);
      expect(find.textContaining('9:00 AM'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      await tester.tap(find.byTooltip('Discard draft'));
      await _settle(tester);
      expect(find.text('Continue your booking'), findsNothing);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('booking_draft_20'), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets(
      'Nearby Taskers filters to Elite near you, and View All keeps it',
      (tester) async {
        tester.view.physicalSize = const Size(390, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final FakeDio dio = homeDio();
        await tester.pumpWidget(
          _host(const HomeScreen(), home: homeModel(dio)),
        );
        await _settle(tester);
        expect(find.text('Nearby Taskers'), findsOneWidget);
        expect(find.text('Featured Taskers'), findsNothing);
        expect(find.text('Closest to you first'), findsOneWidget);

        await tester.ensureVisible(find.text('Elite Only'));
        await tester.tap(find.text('Elite Only'));
        await _settle(tester);
        Map<String, dynamic> query = dio.gets
            .lastWhere((g) => g.url == TASKERS)
            .query!;
        expect(query['isElite'], true);
        // Elite near you: still the closest first.
        expect(query['sort'], 'nearest');
        expect(query['limit'], HOME_FEATURED_LIMIT);
        expect(find.text('Elite taskers near you'), findsOneWidget);

        await tester.ensureVisible(find.text('View All'));
        await tester.tap(find.text('View All'));
        await _settle(tester);
        expect(find.text('All Taskers'), findsOneWidget);
        query = dio.gets.lastWhere((g) => g.url == TASKERS).query!;
        expect(query['isElite'], true);
        expect(query['limit'], TASKER_PAGE_LIMIT);
        await tester.pump(const Duration(seconds: 4));
      },
    );

    testWidgets('Top Rated sorts by rating, and an empty Elite says so', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final FakeDio dio = homeDio();
      dio.stub(
        TASKERS,
        (Map<String, dynamic>? query) => query?['isElite'] == true
            ? {
                ...taskersBody,
                'items': const [],
                'totalItems': 0,
                'totalPages': 0,
              }
            : taskersBody,
      );
      await tester.pumpWidget(_host(const HomeScreen(), home: homeModel(dio)));
      await _settle(tester);

      await tester.ensureVisible(find.text('Top Rated'));
      await tester.tap(find.text('Top Rated'));
      await _settle(tester);
      expect(
        dio.gets.lastWhere((g) => g.url == TASKERS).query!['sort'],
        'rating_desc',
      );
      expect(find.text('Highest rated near you'), findsOneWidget);

      await tester.tap(find.text('Elite Only'));
      await _settle(tester);
      expect(find.text('No Elite taskers near you yet.'), findsOneWidget);
      // The chips stay, to switch back.
      expect(find.text('Nearest'), findsOneWidget);
      expect(find.text('View All'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('scrolling to the end pages in the next taskers', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final List<Map<String, dynamic>> firstPage =
          List<Map<String, dynamic>>.from(taskersBody['items'] as List);
      Map<String, dynamic> renamed(Map<String, dynamic> item, String id) => {
        ...item,
        'id': id,
        'name': 'Tasker $id',
      };
      final FakeDio dio = homeDio();
      dio.stub(
        TASKERS,
        (Map<String, dynamic>? query) => '${query?['page']}' == '2'
            ? {
                ...taskersBody,
                'page': 2,
                'totalPages': 2,
                'totalItems': 4,
                'items': [
                  renamed(firstPage.first, '90'),
                  renamed(firstPage.first, '91'),
                ],
              }
            : {...taskersBody, 'totalPages': 2, 'totalItems': 4},
      );

      await tester.pumpWidget(
        _host(const AvailableTaskersScreen.all(), home: homeModel(dio)),
      );
      await _settle(tester);
      expect(find.text('Tasker 90'), findsNothing);

      await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
      await _settle(tester);

      expect(
        dio.gets.where((g) => g.url == TASKERS && g.query?['page'] == 2),
        hasLength(1),
      );
      expect(find.text('Tasker 90'), findsOneWidget);
      expect(find.text('Tasker 91'), findsOneWidget);
      // Nothing left, so no "Show more" and no third request.
      expect(find.text('Show more taskers'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 4));
    });

    test('the directory is the category search without the trade', () {
      final HomeViewModel home = homeModel(homeDio())..openAllTaskers();

      expect(home.showingAllTaskers, isTrue);
      expect(home.query.serviceSlug, isEmpty);
      expect(home.query.limit, TASKER_PAGE_LIMIT);
      expect(home.serviceName, isEmpty);
    });
  });
}
