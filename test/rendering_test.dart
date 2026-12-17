import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_application/views/gradient_container.dart';
import 'package:weather_application/views/hourly_forecast_view.dart';
import 'package:weather_application/views/weekly_forecast_view.dart';

Future<ImageInfo> decode(ImageProvider provider) {
  final result = Completer<ImageInfo>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late ImageStreamListener listener;
  listener = ImageStreamListener(
    (image, _) {
      stream.removeListener(listener);
      result.complete(image);
    },
    onError: (Object error, StackTrace? stack) {
      stream.removeListener(listener);
      result.completeError(error, stack);
    },
  );
  stream.addListener(listener);
  return result.future;
}

void main() {
  testWidgets('forecast icons decode at display resolution, not source size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(devicePixelRatio: 2),
          child: Scaffold(
            body: Column(
              children: const [
                SizedBox(
                  height: 100,
                  child: HourlyForecastTile(
                    id: 801,
                    hour: '12:00',
                    temp: 20,
                    isActive: false,
                  ),
                ),
                WeeklyWeatherTile(
                  day: 'Monday',
                  date: '2026-12-21',
                  temp: 20,
                  icon: 'assets/icons/02d.png',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    await tester.runAsync(() async {
      final original = await decode(const AssetImage('assets/icons/02d.png'));
      final hourly = await decode(images[0].image);
      final weekly = await decode(images[1].image);
      try {
        expect(hourly.image.width, 100);
        expect(weekly.image.width, 120);
        final sourceBytes = original.image.width * original.image.height * 4;
        final hourlyBytes = hourly.image.width * hourly.image.height * 4;
        expect(hourlyBytes, lessThan(sourceBytes ~/ 100));
        debugPrint(
          'Cloud icon decoded RGBA bytes: $sourceBytes -> $hourlyBytes '
          '(50 logical pixels at 2x density)',
        );
      } finally {
        original.dispose();
        hourly.dispose();
        weekly.dispose();
      }
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrolling reuses the static page display list', (tester) async {
    final painter = _CountingPainter();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GradientContainer(
            children: [
              CustomPaint(
                painter: painter,
                child: const SizedBox(height: 2000),
              ),
            ],
          ),
        ),
      ),
    );
    final initialPaints = painter.paints;
    expect(initialPaints, greaterThan(0));
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    for (final offset in [100.0, 200.0, 300.0, 100.0]) {
      scrollable.position.jumpTo(offset);
      await tester.pump();
    }
    expect(painter.paints, initialPaints);
  });
}

class _CountingPainter extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) {
    paints++;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.blue);
  }

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}
