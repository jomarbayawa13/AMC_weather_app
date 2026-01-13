// lib/services/weather_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart'; // Make sure this path is correct

class WeatherService {
  // IMPORTANT: Replace "YOUR_API_KEY" with your actual OpenWeatherMap API key
  static const String _apiKey = "890e2f76a1aa4a3d797418906c031c25";
  static const String _baseUrl = "https://api.openweathermap.org/data/2.5/weather";

  // FIX: This is the missing 'fetchWeather' method that your error message refers to.
  Future<Weather> fetchWeather(String cityName) async {
    // Construct the final URL with the city name, API key, and metric units
    final uri = Uri.parse('$_baseUrl?q=$cityName&appid=$_apiKey&units=metric');

    // Make the HTTP GET request
    final response = await http.get(uri);

    // Check if the request was successful (status code 200)
    if (response.statusCode == 200) {
      // If successful, parse the JSON response body using your Weather.fromJson factory
      return Weather.fromJson(json.decode(response.body));
    } else {
      // If the request failed, throw an exception to be caught by the UI
      throw Exception('Failed to load weather data. Status code: ${response.statusCode}');
    }
  }
}
