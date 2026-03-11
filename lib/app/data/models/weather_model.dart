class WeatherModel {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final String description;
  final String mainCondition;
  final int humidity;
  final double windSpeed;
  final String icon;
  final int sunrise;
  final int sunset;
  final int timezone;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.description,
    required this.mainCondition,
    required this.humidity,
    required this.windSpeed,
    required this.icon,
    required this.sunrise,
    required this.sunset,
    required this.timezone,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'] ?? 'Unknown',
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      tempMin: (json['main']['temp_min'] as num).toDouble(),
      tempMax: (json['main']['temp_max'] as num).toDouble(),
      description: json['weather'][0]['description'] ?? '',
      mainCondition: json['weather'][0]['main'] ?? '',
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      icon: json['weather'][0]['icon'] ?? '01d',
      sunrise: json['sys']['sunrise'] ?? 0,
      sunset: json['sys']['sunset'] ?? 0,
      timezone: json['timezone'] ?? 0,
    );
  }
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final String icon;
  final String description;

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.icon,
    required this.description,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) {
    return HourlyForecast(
      time: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000, isUtc: true),
      temperature: (json['main']['temp'] as num).toDouble(),
      icon: json['weather'][0]['icon'] ?? '01d',
      description: json['weather'][0]['description'] ?? '',
    );
  }
}

class DailyForecast {
  final String day;
  final double tempHigh;
  final double tempLow;
  final String icon;
  final String description;

  DailyForecast({
    required this.day,
    required this.tempHigh,
    required this.tempLow,
    required this.icon,
    required this.description,
  });
}
