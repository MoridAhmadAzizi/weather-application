import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_application/services/api_helper.dart';

final hourlyWeatherProvider = FutureProvider((ref) async {
  return ApiHelper.getHourlyForecast();
}, retry: (retryCount, error) => null);
