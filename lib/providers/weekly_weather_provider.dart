import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_application/services/api_helper.dart';

final weeklyWeatherProvider = FutureProvider((ref) async {
  return ApiHelper.getWeeklyForecast();
}, retry: (retryCount, error) => null);
