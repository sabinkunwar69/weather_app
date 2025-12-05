class Weather {
  final String cityName;
  final String temperature;
  final String description;
  final String condition;
  final String animation;
  final int humidity;
  final double windSpeed;
  final String sunrise;
  final String sunset;

  Weather({
    this.cityName = 'Unknown City',
    this.temperature = '0°C',
    this.description = 'No description',
    this.condition = 'Clear',
    this.animation = 'assets/clear.json',
    this.humidity = 0,
    this.windSpeed = 0.0,
    this.sunrise = 'N/A',
    this.sunset = 'N/A',
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    final weather = json['weather'][0];
    final wind = json['wind'];
    final sys = json['sys'];
    final timezone = json['timezone'] ?? 0;

    String formatTimestamp(int timestamp, int timezoneOffset) {
      if (timestamp == 0) return 'N/A';
      final dateTimeUtc = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000, isUtc: true);
      final localTime = dateTimeUtc.add(Duration(seconds: timezoneOffset));
      final hour = localTime.hour.toString().padLeft(2, '0');
      final minute = localTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }

    return Weather(
      cityName: json['name'] ?? 'Unknown City',
      temperature: '${main?['temp']?.round() ?? 0}°C',
      description: weather?['main'] ?? 'No description',
      condition: weather?['main'] ?? 'Clear',
      animation: _getWeatherAnimation(weather?['main'] ?? ''),
      humidity: main?['humidity']?.toInt() ?? 0,
      windSpeed: wind?['speed']?.toDouble() ?? 0.0,
      sunrise: formatTimestamp(sys?['sunrise'] ?? 0, timezone),
      sunset: formatTimestamp(sys?['sunset'] ?? 0, timezone),
    );
  }

  static String _getWeatherAnimation(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return 'assets/clear.json';
      case 'clouds':
        return 'assets/clouds.json';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/rain.json';
      case 'thunderstorm':
        return 'assets/storm.json';
      case 'snow':
        return 'assets/snow.json';
      case 'mist':
      case 'fog':
        return 'assets/mist.json';
      default:
        return 'assets/clear.json';
    }
  }
}
