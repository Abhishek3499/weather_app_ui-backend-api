import 'package:flutter/material.dart';

class WeatherMeta {
  const WeatherMeta({
    required this.emoji,
    required this.label,
    required this.gradientColors,
    required this.animationAsset,
    required this.isNight,
  });

  final String emoji;
  final String label;
  final List<Color> gradientColors;
  final String animationAsset;
  final bool isNight;
}

class WeatherCodeHelper {
  static const _clearDay = [Color(0xFF4facfe), Color(0xFF00f2fe)];
  static const _partlyCloudy = [Color(0xFF536976), Color(0xFF292e49)];
  static const _cloudy = [Color(0xFF485563), Color(0xFF29323c)];
  static const _rainy = [Color(0xFF1c1c2e), Color(0xFF2d3561)];
  static const _thunderstorm = [Color(0xFF0f0c29), Color(0xFF302b63)];
  static const _snowy = [Color(0xFFe0eafc), Color(0xFFcfdef3)];
  static const _foggy = [Color(0xFF3d3d3d), Color(0xFF757575)];
  static const _nightClear = [Color(0xFF0d1b2a), Color(0xFF1b2838)];
  static const _nightCloudy = [Color(0xFF1a1a2e), Color(0xFF16213e)];

  static bool isNightHour(int hour) => hour >= 19 || hour < 6;

  static String animationAssetForCode(int code, {required bool isNight}) {
    if (code == 0) {
      return isNight
          ? 'assets/animations/night.json'
          : 'assets/animations/sunny.json';
    }
    if (code == 1 || code == 2 || code == 3) {
      return 'assets/animations/cloudy.json';
    }
    if (code == 45 || code == 48) {
      return 'assets/animations/foggy.json';
    }
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return 'assets/animations/rainy.json';
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return 'assets/animations/snowy.json';
    }
    if (code >= 95 && code <= 99) {
      return 'assets/animations/stormy.json';
    }
    return 'assets/animations/cloudy.json';
  }

  static WeatherMeta getMeta(int code, {required int hour}) {
    final isNight = isNightHour(hour);
    final animationAsset = animationAssetForCode(code, isNight: isNight);

    if (code == 0) {
      return WeatherMeta(
        emoji: isNight ? '🌙' : '☀️',
        label: isNight ? 'Clear Night' : 'Clear Sky',
        gradientColors: isNight ? _nightClear : _clearDay,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }
    if (code == 1 || code == 2) {
      return WeatherMeta(
        emoji: '🌤️',
        label: 'Partly Cloudy',
        gradientColors: isNight ? _nightCloudy : _partlyCloudy,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }
    if (code == 3) {
      return WeatherMeta(
        emoji: '☁️',
        label: 'Overcast',
        gradientColors: isNight ? _nightCloudy : _cloudy,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }
    if (code == 45 || code == 48) {
      return WeatherMeta(
        emoji: '🌫️',
        label: 'Foggy',
        gradientColors: _foggy,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return WeatherMeta(
        emoji: '🌧️',
        label: code >= 80 ? 'Rain Showers' : 'Rainy',
        gradientColors: _rainy,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return WeatherMeta(
        emoji: '❄️',
        label: 'Snowy',
        gradientColors: _snowy,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }
    if (code >= 95 && code <= 99) {
      return WeatherMeta(
        emoji: '⛈️',
        label: 'Thunderstorm',
        gradientColors: _thunderstorm,
        animationAsset: animationAsset,
        isNight: isNight,
      );
    }

    return WeatherMeta(
      emoji: '☁️',
      label: 'Cloudy',
      gradientColors: isNight ? _nightCloudy : _cloudy,
      animationAsset: animationAsset,
      isNight: isNight,
    );
  }
}
