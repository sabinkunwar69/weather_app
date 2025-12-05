import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:weather_app/weather_model.dart';
import 'package:weather_app/weather_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _weatherService = WeatherService();
  final _cityController = TextEditingController();
  late Future<Weather> _weather;

  @override
  void initState() {
    super.initState();
    _weather = _weatherService.fetchWeather('Biratnagar');
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _search() {
    if (_cityController.text.isNotEmpty) {
      setState(() {
        _weather = _weatherService.fetchWeather(_cityController.text);
      });
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _weather = _weatherService.fetchWeather(_cityController.text.isNotEmpty ? _cityController.text : 'Biratnagar');
    });
  }

  Color _getBackgroundColor(String? condition) {
    switch (condition) {
      case 'Clear':
        return Colors.blue.shade200;
      case 'Clouds':
        return Colors.grey.shade400;
      case 'Rain':
      case 'Drizzle':
      case 'Shower rain':
        return Colors.blueGrey.shade400;
      case 'Thunderstorm':
        return Colors.deepPurple.shade400;
      case 'Snow':
        return Colors.lightBlue.shade100;
      case 'Mist':
      case 'Fog':
        return Colors.grey.shade500;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Weather>(
        future: _weather,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          Color backgroundColor = Colors.white;
          Widget bodyContent;

          if (snapshot.hasData) {
            final weather = snapshot.data!;
            backgroundColor = _getBackgroundColor(weather.condition);
            bodyContent = RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                children: [
                  SizedBox(height: AppBar().preferredSize.height), // Spacer for status bar
                  _buildSearchField(),
                  const SizedBox(height: 40),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          weather.cityName,
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          weather.temperature,
                          style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                        const SizedBox(height: 10),
                        Lottie.asset(weather.animation, width: 200, height: 200),
                        const SizedBox(height: 10),
                        Text(
                          weather.description,
                          style: const TextStyle(fontSize: 24, color: Colors.black87),
                        ),
                        const SizedBox(height: 40),
                        _buildWeatherDetails(weather),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            bodyContent = _buildErrorState();
          } else {
            bodyContent = _buildInitialState();
          }

          return AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            color: backgroundColor,
            child: bodyContent,
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextField(
        controller: _cityController,
        decoration: InputDecoration(
          hintText: 'Enter a city',
          filled: true,
          fillColor: Colors.white.withOpacity(0.3),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
          prefixIcon: const Icon(Icons.search, color: Colors.black),
          hintStyle: const TextStyle(color: Colors.black54),
        ),
        style: const TextStyle(color: Colors.black),
        onSubmitted: (value) => _search(),
      ),
    );
  }

  Widget _buildWeatherDetails(Weather weather) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        _buildDetailItem('Sunrise', weather.sunrise),
        _buildDetailItem('Sunset', weather.sunset),
        _buildDetailItem('Humidity', '${weather.humidity}%'),
        _buildDetailItem('Wind Speed', '${weather.windSpeed} km/h'),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.black87)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('City not found or an error occurred.', style: TextStyle(fontSize: 18, color: Colors.red)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _refresh,
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Please enter a city to get the weather.', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          _buildSearchField(),
        ],
      ),
    );
  }
}
