import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/weather_model.dart';

class WeatherDetails extends StatelessWidget {
  const WeatherDetails({super.key, required this.weather});

  final WeatherModel weather;

  @override
  Widget build(BuildContext context) {
    final current = weather.current;

    final items = [
      _DetailItem(
        label: 'Humidity',
        value: current.humidity.round().toString(),
        unit: '%',
        icon: Icons.water_drop_outlined,
        gradient: const [Color(0xFF4facfe), Color(0xFF00f2fe)],
      ),
      _DetailItem(
        label: 'Wind',
        value: current.windSpeed.round().toString(),
        unit: 'km/h',
        icon: Icons.air,
        gradient: const [Color(0xFF43e97b), Color(0xFF38f9d7)],
      ),
      _DetailItem(
        label: 'UV Index',
        value: current.uvIndex.round().toString(),
        unit: '',
        icon: Icons.wb_sunny_outlined,
        gradient: const [Color(0xFFf7971e), Color(0xFFffd200)],
      ),
      _DetailItem(
        label: 'Pressure',
        value: current.pressure.round().toString(),
        unit: 'hPa',
        icon: Icons.speed,
        gradient: const [Color(0xFFa18cd1), Color(0xFFfbc2eb)],
      ),
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
            ),
            itemBuilder: (context, index) => _DetailCard(item: items[index]),
          ),
        ),
      ),
    );
  }
}

class _DetailItem {
  const _DetailItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.gradient,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final List<Color> gradient;
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.item});

  final _DetailItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                colors: item.gradient,
              ),
            ),
            child: Icon(item.icon, color: Colors.white, size: 18),
          ),
          const Spacer(),
          Text(
            item.label,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                item.value,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item.unit.isNotEmpty) ...[
                const SizedBox(width: 2),
                Text(
                  item.unit,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
