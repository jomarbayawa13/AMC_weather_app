import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _cityController = TextEditingController();
  Weather? _weather;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Fetch weather for a default city when the screen loads
    _fetchWeatherData("Manila");
  }

  Future<void> _fetchWeatherData(String cityName) async {
    // Only show loading indicator if there's no weather data yet
    if (_weather == null) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final weather = await _weatherService.fetchWeather(cityName);
      setState(() {
        _weather = weather;
        _isLoading = false; // Data loaded
        _error = null; // Clear previous errors
      });
    } catch (e) {
      setState(() {
        _error = "Could not fetch weather for '$cityName'. Please check the city name.";
        _isLoading = false; // Stop loading
      });
    }
  }

  // --- NEW: Method to show the search dialog ---
  Future<void> _showSearchDialog() async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Search City'),
          content: TextField(
            controller: _cityController,
            decoration: const InputDecoration(hintText: "Enter a city name"),
            autofocus: true,
            onSubmitted: (_) => _submitCitySearch(),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Search'),
              onPressed: _submitCitySearch,
            ),
          ],
        );
      },
    );
  }

  // --- NEW: Method to handle search submission ---
  void _submitCitySearch() {
    if (_cityController.text.isNotEmpty) {
      _fetchWeatherData(_cityController.text);
      _cityController.clear();
      Navigator.of(context).pop(); // Close the dialog
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Weather'),
        backgroundColor: Colors.blueGrey,
        // --- NEW: Add search icon button to the AppBar ---
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
            tooltip: 'Search for a city',
          ),
        ],
      ),
      body: Center(
        child: _buildWeatherBody(),
      ),
    );
  }

  Widget _buildWeatherBody() {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }
    if (_error != null) {
      // Show error but also the last known weather if available
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_weather != null) _buildWeatherSuccessUI(), // Show old data
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    }
    if (_weather == null) {
      return const Text('Search for a city to get weather data.');
    }

    // This is the UI that shows when data is successfully loaded
    return _buildWeatherSuccessUI();
  }

  // --- NEW: Extracted the success UI into its own widget ---
  Widget _buildWeatherSuccessUI() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _weather!.city,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            '${_weather!.temperature.toStringAsFixed(1)}°C',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 10),
          Text(
            _weather!.description,
            style: const TextStyle(fontSize: 24, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 20),
          Text('Humidity: ${_weather!.humidity}%'),
          Text('Wind Speed: ${_weather!.windSpeed} m/s'),
        ],
      ),
    );
  }
}
