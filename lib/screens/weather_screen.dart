import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_application/constants/text_styles.dart';
import 'package:weather_application/extensions/datetime.dart';
import 'package:weather_application/providers/current_weather_provider.dart';
import 'package:weather_application/providers/hourly_weather_provider.dart';
import 'package:weather_application/skeletons/weather_screen_skeleton.dart';
import 'package:weather_application/views/error_view.dart';
import 'package:weather_application/views/gradient_container.dart';
import 'package:weather_application/views/hourly_forecast_view.dart';
import 'package:weather_application/views/weather_info.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    await Future.wait([
      ref.refresh(currentWeatherProvider.future),
      ref.refresh(hourlyWeatherProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherData = ref.watch(currentWeatherProvider);
    return weatherData.when(
      data: (weather) {
        return GradientContainer(
          onRefresh: () => _refresh(ref),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(weather.name, style: TextStyles.h1),
                SizedBox(height: 20),
                Text(DateTime.now().dateTime, style: TextStyles.subtitleText),
                SizedBox(height: 30),
                SizedBox(
                  height: 260,
                  child: Image.asset(
                    'assets/icons/${weather.weather[0].icon.replaceAll('n', 'd')}.png',
                    cacheHeight: (260 * MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                  ),
                ),
                SizedBox(height: 40),
                Text(weather.weather[0].description, style: TextStyles.h2),
              ],
            ),
            SizedBox(height: 40),
            WeatherInfo(weather: weather),
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [Text('Today', style: TextStyles.h2)],
            ),
            SizedBox(height: 15),
            HourlyForecastView(),
          ],
        );
      },
      error: (error, stackTrace) => GradientContainer(
        onRefresh: () => _refresh(ref),
        children: [
          const SizedBox(height: 120),
          ErrorView.retry(
            message: 'Could not load the weather',
            onRetry: () => ref.invalidate(currentWeatherProvider),
          ),
        ],
      ),
      loading: () => WeatherScreenSkeleton(onRefresh: () => _refresh(ref)),
    );
  }
}
