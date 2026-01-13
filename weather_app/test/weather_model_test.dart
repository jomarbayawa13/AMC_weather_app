import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
// Make sure this import path matches your project structure.
import 'package:weather_app/models/weather.dart';

void main() {
  group('Weather.fromJson', () {
    test('should correctly deserialize a realistic OpenWeatherMap JSON for Manila', () {
      // Arrange: A realistic JSON string sample from OpenWeatherMap for Manila.
      const String jsonString = """
      {
        "coord": {"lon": 120.9822, "lat": 14.6042},
        "weather": [{"id": 801, "main": "Clouds", "description": "few clouds", "icon": "02d"}],
        "base": "stations",
        "main": {"temp": 30.25, "feels_like": 35.68, "temp_min": 29.89, "temp_max": 30.25, "pressure": 1010, "humidity": 66},
        "visibility": 10000,
        "wind": {"speed": 3.6, "deg": 100},
        "clouds": {"all": 20},
        "dt": 1673578800,
        "sys": {"type": 1, "id": 8160, "country": "PH", "sunrise": 1673562386, "sunset": 1673602947},
        "timezone": 28800,
        "id": 1701668,
        "name": "Manila",
        "cod": 200
      }
      """;

      // Decode the raw JSON string into a Dart Map.
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Act: Create a Weather instance using the fromJson factory constructor.
      final weather = Weather.fromJson(jsonData);

      // Assert: Verify that the object was created with the correct property values.
      expect(weather, isA<Weather>());

      // Use the property names from your Weather class: 'city' and 'description'.
      expect(weather.city, 'Manila');
      expect(weather.temperature, 30.25);
      expect(weather.description, 'Clouds'); // Maps from 'weather[0]['main']'
      expect(weather.humidity, 66);
      expect(weather.windSpeed, 3.6);
    });

    test('should handle null or missing values gracefully using defaults', () {
      // Arrange: A JSON string with missing data.
      const String jsonString = """
      {
        "coord": {"lon": 120.9822, "lat": 14.6042},
        "weather": [],
        "main": {},
        "wind": {}
      }
      """;

      // Decode the raw JSON string.
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      // Act: Create a Weather instance. This would throw an error without the null-aware operators.
      final weather = Weather.fromJson(jsonData);

      // Assert: Verify that the object was created with the default fallback values.
      expect(weather, isA<Weather>());
      expect(weather.city, 'Unknown');
      expect(weather.temperature, 0.0);
      expect(weather.description, 'Unknown');
      expect(weather.humidity, 0);
      expect(weather.windSpeed, 0.0);
    });
  });
}
