import 'dart:convert';

import 'package:http/http.dart' as http;

class GeocodingResult {
  GeocodingResult({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
    this.admin1,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String? admin1;

  String get displayName {
    if (admin1 != null && admin1!.isNotEmpty) {
      return '$name, $admin1';
    }
    return '$name, $country';
  }
}

class GeocodingService {
  static const _baseUrl = 'https://geocoding-api.open-meteo.com/v1/search';

  Future<GeocodingResult> searchCity(String cityName) async {
    final trimmed = cityName.trim();
    if (trimmed.isEmpty) {
      throw GeocodingException('Please enter a city name.');
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'name': trimmed,
        'count': '5',
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw GeocodingException('Failed to search city (${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      throw GeocodingException('No city found for "$trimmed".');
    }

    final first = results.first as Map<String, dynamic>;
    return GeocodingResult(
      name: first['name'] as String,
      latitude: (first['latitude'] as num).toDouble(),
      longitude: (first['longitude'] as num).toDouble(),
      country: first['country'] as String? ?? '',
      admin1: first['admin1'] as String?,
    );
  }
}

class GeocodingException implements Exception {
  GeocodingException(this.message);
  final String message;

  @override
  String toString() => message;
}
