class WeatherModel {
  WeatherModel({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.cityName,
    required this.current,
    required this.hourly,
    required this.daily,
  });

  final double latitude;
  final double longitude;
  final String timezone;
  final String cityName;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  factory WeatherModel.fromJson(Map<String, dynamic> json, {String? cityName}) {
    final currentJson = json['current'] as Map<String, dynamic>;
    final hourlyJson = json['hourly'] as Map<String, dynamic>;
    final dailyJson = json['daily'] as Map<String, dynamic>;

    final hourlyTimes = (hourlyJson['time'] as List).cast<String>();
    final hourlyTemps =
        (hourlyJson['temperature_2m'] as List).cast<num>().map((e) => e.toDouble()).toList();
    final hourlyCodes =
        (hourlyJson['weather_code'] as List).cast<int>();
    final hourlyHumidity =
        (hourlyJson['relative_humidity_2m'] as List).cast<num>().map((e) => e.toDouble()).toList();
    final hourlyWind =
        (hourlyJson['wind_speed_10m'] as List).cast<num>().map((e) => e.toDouble()).toList();

    final hourly = <HourlyForecast>[];
    for (var i = 0; i < hourlyTimes.length; i++) {
      hourly.add(
        HourlyForecast(
          time: DateTime.parse(hourlyTimes[i]),
          temperature: hourlyTemps[i],
          weatherCode: hourlyCodes[i],
          humidity: hourlyHumidity[i],
          windSpeed: hourlyWind[i],
        ),
      );
    }

    final dailyTimes = (dailyJson['time'] as List).cast<String>();
    final dailyCodes = (dailyJson['weather_code'] as List).cast<int>();
    final dailyMax =
        (dailyJson['temperature_2m_max'] as List).cast<num>().map((e) => e.toDouble()).toList();
    final dailyMin =
        (dailyJson['temperature_2m_min'] as List).cast<num>().map((e) => e.toDouble()).toList();

    final daily = <DailyForecast>[];
    for (var i = 0; i < dailyTimes.length; i++) {
      daily.add(
        DailyForecast(
          date: DateTime.parse(dailyTimes[i]),
          weatherCode: dailyCodes[i],
          maxTemp: dailyMax[i],
          minTemp: dailyMin[i],
        ),
      );
    }

    return WeatherModel(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timezone: json['timezone'] as String? ?? 'auto',
      cityName: cityName ?? 'Current Location',
      current: CurrentWeather.fromJson(currentJson),
      hourly: hourly,
      daily: daily,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'timezone': timezone,
      'cityName': cityName,
      'current': current.toJson(),
      'hourly': {
        'time': hourly.map((h) => h.time.toIso8601String()).toList(),
        'temperature_2m': hourly.map((h) => h.temperature).toList(),
        'weather_code': hourly.map((h) => h.weatherCode).toList(),
        'relative_humidity_2m': hourly.map((h) => h.humidity).toList(),
        'wind_speed_10m': hourly.map((h) => h.windSpeed).toList(),
      },
      'daily': {
        'time': daily.map((d) => d.date.toIso8601String().split('T').first).toList(),
        'weather_code': daily.map((d) => d.weatherCode).toList(),
        'temperature_2m_max': daily.map((d) => d.maxTemp).toList(),
        'temperature_2m_min': daily.map((d) => d.minTemp).toList(),
      },
    };
  }
}

class CurrentWeather {
  CurrentWeather({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.apparentTemperature,
    required this.weatherCode,
    required this.windSpeed,
    required this.pressure,
    required this.uvIndex,
  });

  final DateTime time;
  final double temperature;
  final double humidity;
  final double apparentTemperature;
  final int weatherCode;
  final double windSpeed;
  final double pressure;
  final double uvIndex;

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: DateTime.parse(json['time'] as String),
      temperature: (json['temperature_2m'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).toDouble(),
      apparentTemperature: (json['apparent_temperature'] as num).toDouble(),
      weatherCode: json['weather_code'] as int,
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
      pressure: (json['surface_pressure'] as num).toDouble(),
      uvIndex: (json['uv_index'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time.toIso8601String(),
      'temperature_2m': temperature,
      'relative_humidity_2m': humidity,
      'apparent_temperature': apparentTemperature,
      'weather_code': weatherCode,
      'wind_speed_10m': windSpeed,
      'surface_pressure': pressure,
      'uv_index': uvIndex,
    };
  }
}

class HourlyForecast {
  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.humidity,
    required this.windSpeed,
  });

  final DateTime time;
  final double temperature;
  final int weatherCode;
  final double humidity;
  final double windSpeed;
}

class DailyForecast {
  DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;
}
