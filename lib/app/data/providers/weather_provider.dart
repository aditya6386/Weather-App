import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherProvider {
  static const String _apiKey = '4fba6baa38509d1a3ee528c5790276b8';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<WeatherModel> fetchCurrentWeather(String city) async {
    final url = Uri.parse(
      '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('City not found');
    } else {
      throw Exception('Failed to fetch weather');
    }
  }

  Future<List<HourlyForecast>> fetchHourlyForecast(String city) async {
    final url = Uri.parse(
      '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric&cnt=8',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['list'];
      return list.map((e) => HourlyForecast.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch hourly forecast');
    }
  }

  Future<List<DailyForecast>> fetchDailyForecast(String city) async {
    final url = Uri.parse(
      '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric&cnt=40',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['list'];

      final Map<String, List<dynamic>> grouped = {};
      for (var item in list) {
        final date = DateTime.fromMillisecondsSinceEpoch(
          item['dt'] * 1000,
          isUtc: true,
        );
        final dayKey = '${date.year}-${date.month}-${date.day}';
        grouped.putIfAbsent(dayKey, () => []).add(item);
      }

      final List<DailyForecast> dailyForecasts = [];
      final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

      grouped.forEach((key, items) {
        final temps = items.map((e) => (e['main']['temp'] as num).toDouble());
        final high = temps.reduce((a, b) => a > b ? a : b);
        final low = temps.reduce((a, b) => a < b ? a : b);
        final middleItem = items[items.length ~/ 2];
        final icon = middleItem['weather'][0]['icon'] ?? '01d';
        final desc = middleItem['weather'][0]['description'] ?? '';

        final date = DateTime.fromMillisecondsSinceEpoch(
          items[0]['dt'] * 1000,
          isUtc: true,
        );

        final now = DateTime.now().toUtc();
        final isToday =
            date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;

        final dayLabel = isToday ? 'Today' : dayNames[date.weekday - 1];

        dailyForecasts.add(
          DailyForecast(
            day: dayLabel,
            tempHigh: high,
            tempLow: low,
            icon: icon,
            description: desc,
          ),
        );
      });

      return dailyForecasts.take(10).toList();
    } else {
      throw Exception('Failed to fetch daily forecast');
    }
  }
}
