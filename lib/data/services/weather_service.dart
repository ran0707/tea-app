import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherData {
  final double tempCelsius;
  final String main;
  final String description;
  final String iconCode;
  final String city;

  WeatherData({
    required this.tempCelsius,
    required this.main,
    required this.description,
    required this.iconCode,
    required this.city,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      tempCelsius: json['main']['temp'].toDouble(),
      main: json['weather'][0]['main'],
      description: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      city: json['name'] ?? '',
    );
  }
}

class WeatherService {
  static const String _apiKey = '0767d0351a02c280d9472d4f7ff2b9fe';

  // You can use city name or coordinates.
  static Future<WeatherData?> fetchWeatherByCoords({
    required double lat,
    required double lon,
  }) async {
    final url =
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final jsonMap = jsonDecode(response.body);
      return WeatherData.fromJson(jsonMap);
    } else {
      return null;
    }
  }

  static Future<WeatherData?> fetchWeatherByCity(String city) async {
    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$_apiKey&units=metric';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final jsonMap = jsonDecode(response.body);
      return WeatherData.fromJson(jsonMap);
    } else {
      return null;
    }
  }
}
