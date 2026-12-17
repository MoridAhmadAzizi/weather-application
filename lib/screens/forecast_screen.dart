import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_application/providers/hourly_weather_provider.dart';
import 'package:weather_application/providers/weekly_weather_provider.dart';
import 'package:weather_application/constants/text_styles.dart';
import 'package:weather_application/extensions/datetime.dart';
import 'package:weather_application/views/gradient_container.dart';
import 'package:weather_application/views/hourly_forecast_view.dart';
import 'package:weather_application/views/weekly_forecast_view.dart';

class ForecastScreen extends ConsumerWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: GradientContainer(
        onRefresh: () async {
          await Future.wait([
            ref.refresh(hourlyWeatherProvider.future),
            ref.refresh(weeklyWeatherProvider.future),
          ]);
        },
        children: [
          Align(
            alignment: Alignment.center,
            child: Text('Forecast Report', style: TextStyles.h1),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Today', style: TextStyles.h2),
              Text(DateTime.now().dateTime, style: TextStyles.subtitleText),
            ],
          ),
          SizedBox(height: 20),
          HourlyForecastView(),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [Text('Next Forecast', style: TextStyles.h1)],
          ),
          SizedBox(height: 20),
          const WeeklyForecastView(),
        ],
      ),
    );
  }
}
