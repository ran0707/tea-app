import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../data/services/weather_service.dart';
import '../../../data/services/location_service.dart';

class WeatherCardLive extends StatefulWidget {
  const WeatherCardLive({super.key});

  @override
  State<WeatherCardLive> createState() => _WeatherCardLiveState();
}

class _WeatherCardLiveState extends State<WeatherCardLive> {
  WeatherData? weather;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final position = await LocationService.getUserLocation();
      if (position != null) {
        final w = await WeatherService.fetchWeatherByCoords(
          lat: position.latitude,
          lon: position.longitude,
        );
        setState(() {
          weather = w;
          loading = false;
        });
      } else {
        setState(() {
          error = 'Location permission denied';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Error fetching weather';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 105,
      decoration: BoxDecoration(
        color: const Color(0xFFa2d2ff),
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 22),
      child: loading
          ? const Row(
              children: [
                CircularProgressIndicator(color: Colors.black),
                SizedBox(width: 14),
                Text(
                  'Loading weather...',
                  style: TextStyle(color: Colors.black),
                ),
              ],
            )
          : error != null
          ? Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.black),
                const SizedBox(width: 14),
                Text(error!, style: const TextStyle(color: Colors.black)),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        // This is the new Row to fix the layout
                        children: [
                          const Icon(
                            Symbols.location_on,
                            size: 18,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            weather!.city.isNotEmpty
                                ? weather!.city
                                : "Your Location",
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${weather!.tempCelsius.round()}°C, ${weather!.description}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ],
                  ),
                ),
                Image.network(
                  'https://openweathermap.org/img/wn/${weather!.iconCode}@2x.png',
                  width: 56,
                  height: 56,
                  //errorBuilder: (_, __, ___) => const Icon(Icons.cloud, color: Colors.white, size: 56),
                ),
              ],
            ),
    );
  }
}
