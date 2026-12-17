import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_application/constants/app_colors.dart';
import 'package:weather_application/constants/text_styles.dart';
import 'package:weather_application/extensions/datetime.dart';
import 'package:weather_application/providers/weekly_weather_provider.dart';
import 'package:weather_application/skeletons/weekly_forecast_skeleton.dart';
import 'package:weather_application/utils/get_weather_icons.dart';
import 'package:weather_application/widgets/subscript_text.dart';

class WeeklyForecastView extends ConsumerWidget {
  const WeeklyForecastView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyForecastData = ref.watch(weeklyWeatherProvider);
    return weeklyForecastData.when(
      data: (weeklyWeather) {
        return Column(
          children: List.generate(weeklyWeather.daily.weatherCode.length, (
            index,
          ) {
            final dayOfWeek = DateTime.parse(
              weeklyWeather.daily.time[index],
            ).dayOfWeek;
            final date = weeklyWeather.daily.time[index];
            final temp = weeklyWeather.daily.temperature2mMax[index];
            final icon = weeklyWeather.daily.weatherCode[index];

            return WeeklyWeatherTile(
              day: dayOfWeek,
              date: date,
              temp: temp.toInt(),
              icon: getWeatherIcon2(icon),
            );
          }),
        );
      },
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      loading: () => WeeklyForecastSkeleton(),
    );
  }
}

class WeeklyWeatherTile extends StatelessWidget {
  const WeeklyWeatherTile({
    super.key,
    required this.day,
    required this.date,
    required this.temp,
    required this.icon,
  });

  final String day;
  final String date;
  final int temp;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      margin: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.accentBlue,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              Text(day, style: TextStyles.h3),
              const SizedBox(height: 5),
              Text(date, style: TextStyles.subtitleText),
            ],
          ),
          SubscriptText(
            text: temp.toString(),
            superScript: "\u00B0C",
            color: AppColors.white,
            superScriptColor: AppColors.grey,
          ),
          Image.asset(
            icon,
            width: 60,
            cacheWidth: (60 * MediaQuery.devicePixelRatioOf(context)).ceil(),
          ),
        ],
      ),
    );
  }
}
