import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../utils/weather_code_helper.dart';
import 'weather_animation.dart';

class HourlyForecastWidget extends StatelessWidget {
  const HourlyForecastWidget({
    super.key,
    required this.weather,
    required this.gradientColors,
    required this.isNight,
  });

  final WeatherModel weather;
  final List<Color> gradientColors;
  final bool isNight;

  @override
  Widget build(BuildContext context) {
    final now = weather.current.time;
    final hours = weather.hourly
        .where((h) => !h.time.isBefore(now))
        .take(24)
        .toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: SizedBox(
            height: 130,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: hours.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final hour = hours[index];
                final isCurrent = hour.time.hour == now.hour &&
                    hour.time.day == now.day;
                final hourNight = WeatherCodeHelper.isNightHour(hour.time.hour);

                return _HourlyItem(
                  time: hour.time,
                  temperature: hour.temperature,
                  weatherCode: hour.weatherCode,
                  isCurrent: isCurrent,
                  isNight: hourNight,
                  gradientColors: gradientColors,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HourlyItem extends StatelessWidget {
  const _HourlyItem({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.isCurrent,
    required this.isNight,
    required this.gradientColors,
  });

  final DateTime time;
  final double temperature;
  final int weatherCode;
  final bool isCurrent;
  final bool isNight;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    final timeLabel = DateFormat('HH:mm').format(time);

    return Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: isCurrent
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              )
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            timeLabel,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 11,
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          WeatherAnimation(
            weatherCode: weatherCode,
            isNight: isNight,
            width: 40,
            height: 40,
          ),
          Text(
            '${temperature.round()}°',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
