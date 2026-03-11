import 'package:get/get.dart';
import '../../data/models/weather_model.dart';
import '../../data/providers/weather_provider.dart';
import '../../services/notification_service.dart';

class HomeController extends GetxController {
  final WeatherProvider _weatherProvider = WeatherProvider();

  final Rxn<WeatherModel> weather = Rxn<WeatherModel>();
  final RxList<HourlyForecast> hourlyForecasts = <HourlyForecast>[].obs;
  final RxList<DailyForecast> dailyForecasts = <DailyForecast>[].obs;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxString currentCity = 'Dhaka'.obs;
  final RxBool isSearching = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchWeather(currentCity.value);
  }

  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await Future.wait([
        _weatherProvider.fetchCurrentWeather(city),
        _weatherProvider.fetchHourlyForecast(city),
        _weatherProvider.fetchDailyForecast(city),
      ]);

      weather.value = results[0] as WeatherModel;
      hourlyForecasts.value = results[1] as List<HourlyForecast>;
      dailyForecasts.value = results[2] as List<DailyForecast>;
      currentCity.value = city;

      _checkAndNotify(weather.value!);

      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().scheduleDailyBriefing(
          cityName: weather.value!.cityName,
          temperature: weather.value!.temperature,
          description: weather.value!.description,
        );
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
      isSearching.value = false;
    }
  }

  /// Sends a local push notification based on weather conditions
  void _checkAndNotify(WeatherModel w) {
    if (!Get.isRegistered<NotificationService>()) return;
    final notif = Get.find<NotificationService>();

    final condition = w.mainCondition.toLowerCase();
    final city = w.cityName;

    if (condition.contains('thunderstorm')) {
      notif.showWeatherAlert(
        title: '⛈️ Thunderstorm Warning — $city',
        body: 'Severe thunderstorm expected. Stay indoors and stay safe!',
        payload: 'thunderstorm',
      );
    } else if (condition.contains('rain') || condition.contains('drizzle')) {
      notif.showWeatherAlert(
        title: '🌧️ Rain Alert — $city',
        body:
            '${_capitalize(w.description)} expected today. Don\'t forget your umbrella!',
        payload: 'rain',
      );
    } else if (condition.contains('snow')) {
      notif.showWeatherAlert(
        title: '❄️ Snow Alert — $city',
        body: 'Snowfall expected. Drive carefully and dress warmly!',
        payload: 'snow',
      );
    } else if (w.temperature >= 40) {
      notif.showWeatherAlert(
        title: '🔥 Extreme Heat — $city',
        body:
            '${w.temperature.round()}°C today! Stay hydrated and avoid direct sunlight.',
        payload: 'heat',
      );
    } else if (condition.contains('clear') && w.temperature > 25) {
      notif.showWeatherAlert(
        title: '☀️ Great Weather — $city',
        body:
            'Clear skies at ${w.temperature.round()}°C. Perfect day to go outside!',
        payload: 'clear',
      );
    }
  }

  /// Returns the background gradient colors based on weather condition
  List<int> getBackgroundColors(String? condition) {
    switch (condition?.toLowerCase()) {
      case 'rain':
      case 'drizzle':
        return [0xFF3a7bd5, 0xFF2c5f8a, 0xFF1a3a5c];
      case 'thunderstorm':
        return [0xFF1a1a2e, 0xFF16213e, 0xFF0f0f23];
      case 'snow':
        return [0xFF8ec5fc, 0xFFe0c3fc, 0xFF8ec5fc];
      case 'mist':
      case 'fog':
      case 'haze':
        return [0xFF89a4c7, 0xFF6b8fa8, 0xFF4d7193];
      default:
        return [0xFF4FC3F7, 0xFF29B6F6, 0xFF0288D1];
    }
  }

  String formatHourLabel(DateTime time) {
    final hour = time.toLocal().hour;
    if (hour == 0) return '12AM';
    if (hour == 12) return '12PM';
    if (hour < 12) return '${hour}AM';
    return '${hour - 12}PM';
  }

  /// Check if a given UTC time falls near sunset
  bool isSunsetHour(DateTime time, WeatherModel? w) {
    if (w == null) return false;
    final sunsetTime = DateTime.fromMillisecondsSinceEpoch(
      w.sunset * 1000,
      isUtc: true,
    );
    final diff = time.difference(sunsetTime).abs();
    return diff.inMinutes < 90;
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s
        .split(' ')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}
