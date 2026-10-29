// Years of experience per service, on the tasker's profile.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker.dart';
import 'package:latache/Home/model/tasker_service.dart';
import 'package:latache/Home/widgets/tasker_services_list.dart';
import 'package:latache/l10n/app_localizations.dart';

void main() {
  group('a service', () {
    test('reads its years of experience, and null where not said', () {
      final List<TaskerService> services = TaskerService.listFrom([
        {'id': 1, 'name': 'Plumbing', 'slug': 'plumbing', 'hourlyRate': 45, 'yearsOfExperience': 6},
        {'id': 2, 'name': 'Painting', 'slug': 'painting', 'hourlyRate': 40, 'yearsOfExperience': 0},
        {'id': 3, 'name': 'Moving', 'slug': 'moving', 'hourlyRate': 30, 'yearsOfExperience': null},
        {'id': 4, 'name': 'Cleaning', 'slug': 'cleaning', 'hourlyRate': 25},
      ]);

      expect(services.map((s) => s.yearsOfExperience), [6, 0, null, null]);
    });

    test('a profile keeps them on its services', () {
      final Tasker tasker = Tasker.fromJson({
        'id': 16,
        'name': 'Sara',
        'services': [
          {'id': 1, 'name': 'Plumbing', 'slug': 'plumbing', 'hourlyRate': 45, 'yearsOfExperience': 6},
        ],
      });

      expect(tasker.services.single.yearsOfExperience, 6);
    });
  });

  group('the services list', () {
    Future<void> pump(WidgetTester tester, List<TaskerService> services, {Size size = const Size(390, 800)}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TaskerServicesList(services: services, currency: Currency.fallback),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows each service with its years and rate', (tester) async {
      await pump(tester, const [
        TaskerService(id: '1', name: 'Plumbing', slug: 'plumbing', hourlyRate: 45, yearsOfExperience: 6),
        TaskerService(id: '2', name: 'Painting', slug: 'painting', hourlyRate: 40, yearsOfExperience: 1),
        TaskerService(id: '3', name: 'Tiling', slug: 'tiling', hourlyRate: 35, yearsOfExperience: 0),
      ]);

      expect(find.text('Plumbing'), findsOneWidget);
      expect(find.text('6 yrs experience'), findsOneWidget);
      expect(find.text('1 yr experience'), findsOneWidget);
      expect(find.text('Under 1 yr experience'), findsOneWidget);
      expect(find.text('${Currency.fallback.format(45)}/hr'), findsOneWidget);
    });

    testWidgets('says nothing about experience the tasker never set', (tester) async {
      await pump(tester, const [
        TaskerService(id: '1', name: 'Moving', slug: 'moving', hourlyRate: 30),
      ]);

      expect(find.text('Moving'), findsOneWidget);
      expect(find.textContaining('experience'), findsNothing);
    });

    testWidgets('fits a narrow phone with a long name', (tester) async {
      await pump(
        tester,
        const [
          TaskerService(
            id: '1',
            name: 'Ceiling Fan Installation and Electrical Repairs',
            slug: 'ceiling-fan-installation',
            hourlyRate: 1250,
            yearsOfExperience: 12,
          ),
        ],
        size: const Size(320, 600),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('12 yrs experience'), findsOneWidget);
    });
  });
}
