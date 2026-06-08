import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../utils/weather_code_helper.dart';
import 'weather_animation.dart';

class MainWeatherCard extends StatelessWidget {
  const MainWeatherCard({
    super.key,
    required this.weather,
    required this.gradientColors,
    required this.meta,
  });

  final WeatherModel weather;
  final List<Color> gradientColors;
  final WeatherMeta meta;

  bool get _isLightBg => meta.gradientColors.first.computeLuminance() > 0.55;

  Color get _primaryText => _isLightBg ? const Color(0xFF1a1a2e) : Colors.white;

  Color get _secondaryText =>
      _isLightBg ? const Color(0xFF1a1a2e).withValues(alpha: 0.7) : Colors.white.withValues(alpha: 0.7);

  @override
  Widget build(BuildContext context) {
    final current = weather.current;
    final dateStr = DateFormat('EEEE, MMMM d').format(current.time);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors
                  .map((c) => c.withValues(alpha: 0.6))
                  .toList(),
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -30,
                right: -20,
                child: _decorativeCircle(120),
              ),
              Positioned(
                bottom: -40,
                left: -30,
                child: _decorativeCircle(100),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on, color: _primaryText, size: 18),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            weather.cityName,
                            style: GoogleFonts.poppins(
                              color: _primaryText,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: GoogleFonts.poppins(
                        color: _secondaryText,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        WeatherAnimation(
                          weatherCode: current.weatherCode,
                          isNight: meta.isNight,
                          width: 120,
                          height: 120,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${current.temperature.round()}°',
                                style: GoogleFonts.poppins(
                                  color: _primaryText,
                                  fontSize: 64,
                                  fontWeight: FontWeight.w300,
                                  height: 1,
                                ),
                              ),
                              Text(
                                meta.label,
                                style: GoogleFonts.poppins(
                                  color: _secondaryText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Feels like ${current.apparentTemperature.round()}°',
                          style: GoogleFonts.poppins(
                            color: _secondaryText,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x80fff5d6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'UV ${current.uvIndex.round()}',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFFb06a00),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: _primaryText.withValues(alpha: 0.2)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem(
                          icon: Icons.water_drop_outlined,
                          value: '${current.humidity.round()}%',
                          label: 'Humidity',
                        ),
                        _statItem(
                          icon: Icons.air,
                          value: '${current.windSpeed.round()} km/h',
                          label: 'Wind',
                        ),
                        _statItem(
                          icon: Icons.speed,
                          value: '${current.pressure.round()}',
                          label: 'Pressure',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _decorativeCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.06),
      ),
    );
  }

  Widget _statItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: _primaryText, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: _primaryText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: _secondaryText,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
