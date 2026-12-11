import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/auth/domain/auth_state.dart';
import 'package:mindful/features/mindful/data/mindful_repositories.dart';
import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/mindful/presentation/check_in_sheet.dart';
import 'package:mindful/features/mindful/presentation/widgets/inner_weather_section.dart';

import '../mindful_fakes.dart';

void main() {
  late FakeMindfulDatasource datasource;
  late MoodCheckinRepository repository;

  setUp(() {
    datasource = FakeMindfulDatasource();
    repository = MoodCheckinRepository(box: FakeBox(), datasource: datasource);
  });

  Widget app(Widget home) => ProviderScope(
    overrides: [
      moodCheckinRepositoryProvider.overrideWith((ref) async => repository),
      currentUserIdProvider.overrideWithValue('u1'),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: Scaffold(body: SingleChildScrollView(child: home)),
    ),
  );

  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showCheckInSheet(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tapCheckIn(WidgetTester tester) async {
    final button = find.text('Check in');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
  }

  testWidgets('needs a weather before checking in', (tester) async {
    await openSheet(tester);

    await tapCheckIn(tester);
    await tester.pumpAndSettle();

    expect(find.byType(CheckInSheet), findsOneWidget);
    expect(repository.getAll(), isEmpty);
  });

  testWidgets('heavy weather replies kindly, offers a pause and saves', (
    tester,
  ) async {
    await openSheet(tester);

    await tester.tap(find.text('Low'));
    await tester.pumpAndSettle();
    expect(find.text('Rain passes. Be gentle with yourself.'), findsOneWidget);
    expect(find.text('Try a 1-minute pause'), findsOneWidget);

    await tester.tap(find.text('Sleep'));
    await tapCheckIn(tester);
    await tester.pumpAndSettle();

    final saved = repository.getAll().single;
    expect(saved.weather, InnerWeather.rainy);
    expect(saved.tags, [CheckinTag.sleep]);
    expect(find.byType(CheckInSheet), findsNothing);
    expect(find.text('Checked in'), findsOneWidget);
  });

  testWidgets('sunny days get no pause nudge', (tester) async {
    await openSheet(tester);

    await tester.tap(find.text('Bright'));
    await tester.pumpAndSettle();

    expect(find.text('Soak it up.'), findsOneWidget);
    expect(find.text('Try a 1-minute pause'), findsNothing);
  });

  testWidgets('the section invites a check-in, then shows the forecast', (
    tester,
  ) async {
    await tester.pumpWidget(app(const InnerWeatherSection()));
    await tester.pumpAndSettle();

    expect(find.text("How's the weather inside?"), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);

    await repository.save(
      testCheckin(id: 'a', at: DateTime.now(), weather: InnerWeather.stormy),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(InnerWeatherSection)),
    );
    container.invalidate(moodCheckinRepositoryProvider);
    await tester.pumpAndSettle();

    expect(find.text("Today's forecast"), findsOneWidget);
    // Once in the forecast, once as today in the week row.
    expect(find.byIcon(Icons.thunderstorm_outlined), findsNWidgets(2));
  });
}
