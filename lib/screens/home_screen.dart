import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

import '../models/weather_model.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../utils/weather_code_helper.dart';
import '../widgets/hourly_forecast.dart';
import '../widgets/main_weather_card.dart';
import '../widgets/seven_day_forecast.dart';
import '../widgets/weather_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _weatherService = WeatherService();
  final _locationService = LocationService();
  final _geocodingService = GeocodingService();

  WeatherModel? _weather;
  bool _isLoading = true;
  bool _locationDenied = false;

  double? _lastLat;
  double? _lastLng;
  String? _lastCityName;
  bool _useGps = true;

  List<Color> _gradientColors = const [
    Color(0xFF4facfe),
    Color(0xFF00f2fe),
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialWeather();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialWeather() async {
    setState(() => _isLoading = true);

    try {
      final position = await _locationService.getCurrentPosition();
      await _fetchWeather(
        latitude: position.latitude,
        longitude: position.longitude,
        useGps: true,
      );
    } on LocationException catch (e) {
      _locationDenied = true;
      final cached = await _weatherService.getCachedWeather();
      if (cached != null && mounted) {
        _applyWeather(cached);
        _showError(e.message);
      } else if (mounted) {
        setState(() => _isLoading = false);
        _showError(e.message);
      }
    } catch (e) {
      final cached = await _weatherService.getCachedWeather();
      if (cached != null && mounted) {
        _applyWeather(cached);
        _showError(e.toString());
      } else if (mounted) {
        setState(() => _isLoading = false);
        _showError(e.toString());
      }
    }
  }

  Future<void> _fetchWeather({
    required double latitude,
    required double longitude,
    String? cityName,
    bool useGps = false,
  }) async {
    setState(() => _isLoading = true);

    try {
      final weather = await _weatherService.fetchWeather(
        latitude: latitude,
        longitude: longitude,
        cityName: cityName,
      );

      _lastLat = latitude;
      _lastLng = longitude;
      _lastCityName = cityName ?? weather.cityName;
      _useGps = useGps;

      if (mounted) _applyWeather(weather);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError(e.toString());
      }
    }
  }

  void _applyWeather(WeatherModel weather) {
    final meta = WeatherCodeHelper.getMeta(
      weather.current.weatherCode,
      hour: weather.current.time.hour,
    );

    setState(() {
      _weather = weather;
      _gradientColors = meta.gradientColors;
      _isLoading = false;
    });
  }

  Future<void> _onGpsTap() async {
    try {
      final position = await _locationService.getCurrentPosition();
      _locationDenied = false;
      await _fetchWeather(
        latitude: position.latitude,
        longitude: position.longitude,
        useGps: true,
      );
    } on LocationException catch (e) {
      _locationDenied = true;
      _showError(e.message);
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _onSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();

    try {
      final result = await _geocodingService.searchCity(query);
      await _fetchWeather(
        latitude: result.latitude,
        longitude: result.longitude,
        cityName: result.displayName,
        useGps: false,
      );
    } catch (e) {
      _showError(e.toString());
    }
  }

  Future<void> _onRefresh() async {
    if (_useGps) {
      await _onGpsTap();
    } else if (_lastLat != null && _lastLng != null) {
      await _fetchWeather(
        latitude: _lastLat!,
        longitude: _lastLng!,
        cityName: _lastCityName,
        useGps: false,
      );
    } else {
      await _loadInitialWeather();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  WeatherMeta? get _meta {
    if (_weather == null) return null;
    return WeatherCodeHelper.getMeta(
      _weather!.current.weatherCode,
      hour: _weather!.current.time.hour,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _gradientColors,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: _SearchBar(
                  controller: _searchController,
                  onSearch: _onSearch,
                  onGps: _onGpsTap,
                  locationDenied: _locationDenied,
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: _gradientColors.first,
                  onRefresh: _onRefresh,
                  child: _isLoading
                      ? _LoadingView()
                      : _weather == null
                          ? _EmptyView(onRetry: _loadInitialWeather)
                          : SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                switchInCurve: Curves.easeIn,
                                switchOutCurve: Curves.easeOut,
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                                child: _WeatherContent(
                                  key: ValueKey(_weather!.current.time),
                                  weather: _weather!,
                                  gradientColors: _gradientColors,
                                  meta: _meta!,
                                ),
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onSearch,
    required this.onGps,
    required this.locationDenied,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;
  final VoidCallback onGps;
  final bool locationDenied;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: TextField(
                  controller: controller,
                  style: GoogleFonts.poppins(color: Colors.white),
                  cursorColor: Colors.white,
                  decoration: InputDecoration(
                    hintText: 'Search city...',
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => onSearch(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _IconButton(icon: Icons.search, onTap: onSearch),
        const SizedBox(width: 8),
        _IconButton(
          icon: Icons.my_location,
          onTap: onGps,
          dimmed: locationDenied,
        ),
      ],
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.onTap,
    this.dimmed = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.white.withValues(alpha: dimmed ? 0.05 : 0.1),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                icon,
                color: Colors.white.withValues(alpha: dimmed ? 0.4 : 0.9),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({
    super.key,
    required this.weather,
    required this.gradientColors,
    required this.meta,
  });

  final WeatherModel weather;
  final List<Color> gradientColors;
  final WeatherMeta meta;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MainWeatherCard(
          weather: weather,
          gradientColors: gradientColors,
          meta: meta,
        ),
        const SizedBox(height: 20),
        Text(
          'Hourly Forecast',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        HourlyForecastWidget(
          weather: weather,
          gradientColors: gradientColors,
          isNight: meta.isNight,
        ),
        const SizedBox(height: 20),
        Text(
          'Weather Details',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        WeatherDetails(weather: weather),
        const SizedBox(height: 20),
        Text(
          '7-Day Forecast',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SevenDayForecast(weather: weather),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.15),
      highlightColor: Colors.white.withValues(alpha: 0.35),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _shimmerBox(height: 320, radius: 24),
          const SizedBox(height: 20),
          _shimmerBox(height: 16, width: 140, radius: 8),
          const SizedBox(height: 12),
          _shimmerBox(height: 130, radius: 16),
          const SizedBox(height: 20),
          _shimmerBox(height: 16, width: 140, radius: 8),
          const SizedBox(height: 12),
          _shimmerBox(height: 200, radius: 16),
          const SizedBox(height: 20),
          _shimmerBox(height: 16, width: 140, radius: 8),
          const SizedBox(height: 12),
          _shimmerBox(height: 280, radius: 16),
        ],
      ),
    );
  }

  Widget _shimmerBox({
    required double height,
    double? width,
    double radius = 12,
  }) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        Icon(
          Icons.cloud_off_outlined,
          size: 64,
          color: Colors.white.withValues(alpha: 0.6),
        ),
        const SizedBox(height: 16),
        Text(
          'Search for a city to get started',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: TextButton(
            onPressed: onRetry,
            child: Text(
              'Try again',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
