class Weather{
  final String city;
  final double temperature;
  final String description;
  final int humidity;
  final double windSpeed;

  Weather({
   required this.city,
   required this.temperature,
   required this.description,
   required this.humidity,
   required this.windSpeed,

});

  factory Weather.fromJson(Map<String, dynamic> json) {
    // The fix is to safely check the 'weather' list before accessing it.
    final weatherList = json['weather'] as List?;
    final description = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList[0]['main'] ?? 'Unknown'
        : 'Unknown';

    return Weather(
      city: json['name'] ?? 'Unknown',
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      // Use the safely parsed description here
      description: description,
      humidity: json['main']['humidity'] ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
    );
  }

}