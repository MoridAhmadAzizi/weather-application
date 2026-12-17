import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_application/main.dart';
import 'package:weather_application/models/hourly_weather.dart';
import 'package:weather_application/models/weather.dart';
import 'package:weather_application/models/weekly_weather.dart';
import 'package:weather_application/providers/current_weather_provider.dart';
import 'package:weather_application/providers/get_weather_by_city_provider.dart';
import 'package:weather_application/providers/hourly_weather_provider.dart';
import 'package:weather_application/providers/weekly_weather_provider.dart';
import 'package:weather_application/widgets/nav_bar_item.dart';

Weather weather(String city) => Weather.fromJson({
  'coord': {'lat': 0.0, 'lon': 0.0},
  'weather': [
    {'id': 800, 'main': 'Clear', 'description': 'clear sky', 'icon': '01d'},
  ],
  'base': 'stations',
  'main': {
    'temp': 20.0,
    'feels_like': 20.0,
    'temp_min': 18.0,
    'temp_max': 22.0,
    'humidity': 40,
  },
  'wind': {'speed': 2.0},
  'clouds': {'all': 0},
  'sys': <String, dynamic>{},
  'dt': 0,
  'timezone': 0,
  'id': 1,
  'name': city,
  'cod': 200,
});

void main() {
  late Map<String, int> calls;
  late bool offline;

  Future<void> mount(WidgetTester tester) async {
    calls = {};
    offline = false;
    void requested(String name) {
      calls.update(name, (value) => value + 1, ifAbsent: () => 1);
      if (offline) throw Exception('Offline');
    }

    await tester.binding.setSurfaceSize(const Size(480, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentWeatherProvider.overrideWith((ref) async {
            requested('current');
            return weather('Kabul');
          }),
          hourlyWeatherProvider.overrideWith((ref) async {
            requested('hourly');
            return const HourlyWeather(
              cod: '200',
              message: 0,
              cnt: 0,
              list: [],
              city: null,
            );
          }),
          weeklyWeatherProvider.overrideWith((ref) async {
            requested('weekly');
            return WeeklyWeather(
              latitude: 0,
              longitude: 0,
              generationtimeMs: 0,
              utcOffsetSeconds: 0,
              timezone: '',
              timezoneAbbreviation: '',
              elevation: 0,
              currentUnits: null,
              current: null,
              dailyUnits: null,
              daily: Daily(
                time: List.generate(7, (i) => '2026-12-${17 + i}'),
                weatherCode: List.filled(7, 0),
                temperature2mMax: List.filled(7, 20),
                temperature2mMin: List.filled(7, 10),
              ),
            );
          }),
          getWeatherByCityProvider.overrideWith((ref, city) async {
            requested(city);
            return weather(city);
          }),
        ],
        child: const MainApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tab(WidgetTester tester, int index) async {
    await tester.tap(find.byType(NavBarItem).at(index));
    await tester.pumpAndSettle();
  }

  Future<void> refresh(WidgetTester tester) async {
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();
  }

  testWidgets('scrolling and tab changes reuse data and preserve search', (
    tester,
  ) async {
    await mount(tester);
    expect(calls, {'current': 1, 'hourly': 1});
    await tab(tester, 2);
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    scrollable.position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(calls['hourly'], 1);
    expect(calls['weekly'], 1);
    await tab(tester, 1);
    await tester.enterText(find.byType(TextField), 'Berlin');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tab(tester, 0);
    await tab(tester, 1);
    expect(find.text('Berlin'), findsWidgets);
    expect(calls['Berlin'], 1);
    expect(calls['current'], 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pull refresh reloads only the data displayed by each page', (
    tester,
  ) async {
    await mount(tester);
    await refresh(tester);
    expect(calls, {'current': 2, 'hourly': 2});
    await tab(tester, 2);
    await refresh(tester);
    expect(calls['current'], 2);
    expect(calls['hourly'], 3);
    expect(calls['weekly'], 2);
    await tab(tester, 1);
    await refresh(tester);
    for (final city in ['London', 'Paris', 'New York', 'Sydney']) {
      expect(calls[city], 2);
    }
    await tester.enterText(find.byType(TextField), 'Berlin');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await refresh(tester);
    expect(calls['Berlin'], 2);
    expect(calls['London'], 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed refresh finishes and a subsequent pull recovers', (
    tester,
  ) async {
    await mount(tester);
    offline = true;
    await refresh(tester);
    expect(find.text('Could not load the weather'), findsOneWidget);
    expect(tester.takeException(), isNull);
    offline = false;
    await refresh(tester);
    expect(find.text('Kabul'), findsOneWidget);
    expect(calls['current'], 3);
    expect(tester.takeException(), isNull);
  });
}
