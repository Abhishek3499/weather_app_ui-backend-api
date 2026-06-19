import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../utils/weather_code_helper.dart';

class WeatherAnimation extends StatelessWidget {
  const WeatherAnimation({
    super.key,
    required this.weatherCode,
    required this.isNight,
    this.width = 120,
    this.height = 120,
  });

  final int weatherCode;
  final bool isNight;
  final double width;
  final double height;

  static final Map<String, LottieComposition> cache = {};

  @override
  Widget build(BuildContext context) {
    final asset = WeatherCodeHelper.animationAssetForCode(
      weatherCode,
      isNight: isNight,
    );

    final cached = cache[asset];
    if (cached != null) {
      return Lottie(
        composition: cached,
        width: width,
        height: height,
        fit: BoxFit.contain,
        repeat: true,
      );
    }

    return Lottie.asset(
      asset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      repeat: true,
      onLoaded: (composition) => cache[asset] = composition,
    );
  }
}
