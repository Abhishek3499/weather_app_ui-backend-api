import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_model.dart';

class WeatherService {
  static const _cacheKey = 'cached_weather_json';
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherModel> fetchWeather({
    required double latitude,
    required double longitude,
    String? cityName,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,surface_pressure,uv_index',
        'hourly':
            'temperature_2m,weather_code,relative_humidity_2m,wind_speed_10m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'timezone': 'auto',
        'forecast_days': '7',
      },
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw WeatherException('Failed to load weather (${response.statusCode})');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final model = WeatherModel.fromJson(
        json,
        cityName: cityName,
      );

      await _cacheWeather(model);
      return model;
    } catch (e) {
      if (e is WeatherException) rethrow;
      final cached = await getCachedWeather();
      if (cached != null) return cached;
      throw WeatherException('No internet connection. Please try again.');
    }
  }

  Future<void> _cacheWeather(WeatherModel model) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(model.toJson());
    await prefs.setString(_cacheKey, payload);
  }

  Future<WeatherModel?> getCachedWeather() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached == null) return null;

    try {
      final json = jsonDecode(cached) as Map<String, dynamic>;
      return WeatherModel.fromJson(
        json,
        cityName: json['cityName'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

class WeatherException implements Exception {
  WeatherException(this.message);
  final String message;

  @override
  String toString() => message;
}
