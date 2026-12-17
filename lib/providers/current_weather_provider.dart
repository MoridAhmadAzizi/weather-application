import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_application/services/api_helper.dart';

final currentWeatherProvider = FutureProvider((ref) {
  return ApiHelper.getCurrentWeather();
}, retry: (retryCount, error) => null);
