import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/weather_model.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final bgColors = controller.getBackgroundColors(
        controller.weather.value?.mainCondition,
      );

      return Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: bgColors.map((c) => Color(c)).toList(),
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: controller.isLoading.value
                ? const _LoadingWidget()
                : controller.errorMessage.value.isNotEmpty
                ? _ErrorWidget(
                    message: controller.errorMessage.value,
                    onRetry: () =>
                        controller.fetchWeather(controller.currentCity.value),
                  )
                : _WeatherContent(
                    weather: controller.weather.value!,
                    hourlyForecasts: controller.hourlyForecasts,
                    dailyForecasts: controller.dailyForecasts,
                    controller: controller,
                  ),
          ),
        ),
      );
    });
  }
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          SizedBox(height: 16),
          Text(
            'Fetching weather...',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, color: Colors.white54, size: 64),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white24,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  final WeatherModel weather;
  final List<HourlyForecast> hourlyForecasts;
  final List<DailyForecast> dailyForecasts;
  final HomeController controller;

  const _WeatherContent({
    required this.weather,
    required this.hourlyForecasts,
    required this.dailyForecasts,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildTopSection()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildHourlySection(),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildDailyForecastCard(),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildTopSection() {
    return Stack(
      children: [
        SizedBox(
          height: 360,
          width: double.infinity,
          child: _WeatherIllustration(condition: weather.mainCondition),
        ),

        Container(
          height: 360,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _SearchBar(controller: controller),
              const SizedBox(height: 16),

              Text(
                weather.cityName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),

              Text(
                '${weather.temperature.round()}°',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 90,
                  fontWeight: FontWeight.w200,
                  height: 1,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _capitalize(weather.description),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  shadows: [Shadow(color: Colors.black26, blurRadius: 6)],
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  'H:${weather.tempMax.round()}°   L:${weather.tempMin.round()}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHourlySection() {
    if (hourlyForecasts.isEmpty) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(46),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            _HourlyCard(
              time: 'Now',
              temp: weather.temperature.round().toString(),
              icon: weather.icon,
              isNow: true,
              isSunset: false,
            ),

            ...hourlyForecasts.map((item) {
              final label = controller.formatHourLabel(item.time);
              final isSunset = controller.isSunsetHour(item.time, weather);
              return _HourlyCard(
                time: label,
                temp: item.temperature.round().toString(),
                icon: item.icon,
                isNow: false,
                isSunset: isSunset,
                sunsetTime: isSunset ? _formatSunsetTime(weather.sunset) : null,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyForecastCard() {
    if (dailyForecasts.isEmpty) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(46),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_month, color: Colors.white70, size: 16),
              SizedBox(width: 6),
              Text(
                '10-DAY FORECAST',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),

          ...dailyForecasts.asMap().entries.map((entry) {
            final i = entry.key;
            final d = entry.value;
            return Column(
              children: [
                _DailyRow(forecast: d),
                if (i < dailyForecasts.length - 1)
                  const Divider(color: Colors.white24, height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s
        .split(' ')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  String _formatSunsetTime(int sunsetEpoch) {
    final sunset = DateTime.fromMillisecondsSinceEpoch(
      sunsetEpoch * 1000,
      isUtc: true,
    ).toLocal();
    final h = sunset.hour > 12 ? sunset.hour - 12 : sunset.hour;
    final m = sunset.minute.toString().padLeft(2, '0');
    final period = sunset.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m$period';
  }
}

class _SearchBar extends StatefulWidget {
  final HomeController controller;

  const _SearchBar({required this.controller});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final TextEditingController _textController = TextEditingController();
  bool _expanded = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _expanded
          ? Row(
              key: const ValueKey('expanded'),
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search city...',
                      hintStyle: const TextStyle(color: Colors.white60),
                      filled: true,
                      fillColor: Colors.white.withAlpha(64),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (val) {
                      if (val.trim().isNotEmpty) {
                        widget.controller.fetchWeather(val.trim());
                      }
                      setState(() => _expanded = false);
                      _textController.clear();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _expanded = false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ],
            )
          : Row(
              key: const ValueKey('collapsed'),
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _expanded = true),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(51),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.search,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _HourlyCard extends StatelessWidget {
  final String time;
  final String temp;
  final String icon;
  final bool isNow;
  final bool isSunset;
  final String? sunsetTime;

  const _HourlyCard({
    required this.time,
    required this.temp,
    required this.icon,
    required this.isNow,
    required this.isSunset,
    this.sunsetTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: isNow ? Colors.white.withAlpha(77) : Colors.white.withAlpha(31),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: isNow ? Colors.white.withAlpha(153) : Colors.white24,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: isNow ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 10),

          if (isSunset && sunsetTime != null) ...[
            const Text('🌅', style: TextStyle(fontSize: 26)),
            const SizedBox(height: 2),
            Text(
              sunsetTime!,
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
            const Text(
              'Sunset',
              style: TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ] else ...[
            _WeatherIconWidget(iconCode: icon, size: 32),
            const SizedBox(height: 8),
            Text(
              '$temp°',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyRow extends StatelessWidget {
  final DailyForecast forecast;

  const _DailyRow({required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: _WeatherIconWidget(iconCode: forecast.icon, size: 28),
          ),

          SizedBox(
            width: 40,
            child: Text(
              '${forecast.tempHigh.round()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Text(
              forecast.day,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          SizedBox(
            width: 40,
            child: Text(
              '${forecast.tempLow.round()}',
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),

          SizedBox(
            width: 40,
            child: Align(
              alignment: Alignment.centerRight,
              child: _WeatherIconWidget(
                iconCode: forecast.icon.replaceAll('d', 'n'),
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherIconWidget extends StatelessWidget {
  final String iconCode;
  final double size;

  const _WeatherIconWidget({required this.iconCode, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      'https://openweathermap.org/img/wn/$iconCode@2x.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) {
        return Text(
          _fallbackEmoji(iconCode),
          style: TextStyle(fontSize: size * 0.75),
        );
      },
    );
  }

  String _fallbackEmoji(String code) {
    if (code.contains('01')) return '☀️';
    if (code.contains('02')) return '⛅';
    if (code.contains('03') || code.contains('04')) return '☁️';
    if (code.contains('09') || code.contains('10')) return '🌧️';
    if (code.contains('11')) return '⛈️';
    if (code.contains('13')) return '❄️';
    if (code.contains('50')) return '🌫️';
    return '🌤️';
  }
}

class _WeatherIllustration extends StatefulWidget {
  final String condition;

  const _WeatherIllustration({required this.condition});

  @override
  State<_WeatherIllustration> createState() => _WeatherIllustrationState();
}

class _WeatherIllustrationState extends State<_WeatherIllustration>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _sunController;
  late Animation<double> _floatAnim;
  late Animation<double> _sunGlow;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _sunController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: 0.0, end: 12.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _sunGlow = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _sunController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _floatController.dispose();
    _sunController.dispose();
    super.dispose();
  }

  bool get _showSun =>
      widget.condition == 'Clear' ||
      widget.condition == 'Clouds' ||
      widget.condition == 'Haze';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_floatAnim, _sunGlow]),
      builder: (context, child) {
        return CustomPaint(
          painter: _SkyPainter(
            floatOffset: _floatAnim.value,
            sunGlow: _sunGlow.value,
            showSun: _showSun,
          ),
        );
      },
    );
  }
}

class _SkyPainter extends CustomPainter {
  final double floatOffset;
  final double sunGlow;
  final bool showSun;

  const _SkyPainter({
    required this.floatOffset,
    required this.sunGlow,
    required this.showSun,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (showSun) _drawSun(canvas, size);
    _drawClouds(canvas, size);
  }

  void _drawSun(Canvas canvas, Size size) {
    final cx = size.width * 0.22;
    final cy = size.height * 0.50 + floatOffset * 0.5;

    canvas.drawCircle(
      Offset(cx, cy),
      80,
      Paint()
        ..color = Color.fromARGB((64 * sunGlow).round(), 255, 229, 127)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );

    canvas.drawCircle(
      Offset(cx, cy),
      58,
      Paint()
        ..color = Color.fromARGB((102 * sunGlow).round(), 255, 215, 64)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );

    canvas.drawCircle(
      Offset(cx, cy),
      48,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFFFFE57F), Color(0xFFFFC107)],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 48)),
    );
  }

  void _drawClouds(Canvas canvas, Size size) {
    _drawCloud(
      canvas,
      offset: Offset(size.width * 0.08, size.height * 0.58 + floatOffset),
      scale: 1.3,
      alpha: 217,
    );
    _drawCloud(
      canvas,
      offset: Offset(size.width * 0.58, size.height * 0.42 - floatOffset * 0.6),
      scale: 1.1,
      alpha: 191,
    );
    _drawCloud(
      canvas,
      offset: Offset(size.width * 0.72, size.height * 0.25 + floatOffset * 0.3),
      scale: 0.7,
      alpha: 140,
    );
  }

  void _drawCloud(
    Canvas canvas, {
    required Offset offset,
    required double scale,
    required int alpha,
  }) {
    final paint = Paint()
      ..color = Color.fromARGB(alpha, 255, 255, 255)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final cx = offset.dx;
    final cy = offset.dy;
    final s = scale;

    canvas.drawCircle(Offset(cx, cy), 30 * s, paint);
    canvas.drawCircle(Offset(cx + 30 * s, cy + 8 * s), 24 * s, paint);
    canvas.drawCircle(Offset(cx + 60 * s, cy), 28 * s, paint);
    canvas.drawCircle(Offset(cx + 85 * s, cy + 10 * s), 20 * s, paint);

    final basePaint = Paint()..color = Color.fromARGB(alpha, 255, 255, 255);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - 5 * s, cy, cx + 90 * s, cy + 30 * s),
        const Radius.circular(20),
      ),
      basePaint,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) =>
      oldDelegate.floatOffset != floatOffset ||
      oldDelegate.sunGlow != sunGlow ||
      oldDelegate.showSun != showSun;
}
