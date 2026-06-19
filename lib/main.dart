import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import 'screens/home_screen.dart';
import 'widgets/weather_animation.dart';

const _allAnimations = [
  'assets/animations/sunny.json',
  'assets/animations/night.json',
  'assets/animations/cloudy.json',
  'assets/animations/rainy.json',
  'assets/animations/snowy.json',
  'assets/animations/stormy.json',
  'assets/animations/foggy.json',
];

Future<void> _preloadAnimations() async {
  for (final asset in _allAnimations) {
    if (!WeatherAnimation.cache.containsKey(asset)) {
      final composition = await AssetLottie(asset).load();
      WeatherAnimation.cache[asset] = composition;
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  _preloadAnimations(); // fire and forget — loads in background
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4facfe),
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
