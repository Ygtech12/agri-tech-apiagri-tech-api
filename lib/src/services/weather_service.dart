import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String apiKey = "35cf2f3230d7dcad91e8c657b1a95642"; 
  static const String baseUrl = "https://api.openweathermap.org/data/2.5/weather";

  // 1. በከተማ ስም ለመፈለግ
  static Future<Map<String, dynamic>?> fetchWeather(String city) async {
    try {
      final encodedCity = Uri.encodeComponent(city);
      final url = "$baseUrl?q=$encodedCity&appid=$apiKey&units=metric&lang=am";
      return await _makeRequest(url);
    } catch (e) {
      print("የከተማ አየር ሁኔታ ስህተት: $e");
      return null;
    }
  }

  // 2. በሎኬሽን (Latitude/Longitude) ለመፈለግ - ይበልጥ ትክክለኛ ነው
  static Future<Map<String, dynamic>?> fetchWeatherByLocation(double lat, double lon) async {
    try {
      final url = "$baseUrl?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=am";
      return await _makeRequest(url);
    } catch (e) {
      print("የሎኬሽን አየር ሁኔታ ስህተት: $e");
      return null;
    }
  }

  // የጋራ የጥያቄ ፋንክሽን
  static Future<Map<String, dynamic>?> _makeRequest(String url) async {
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      print("ስህተት 401: የ API ቁልፍ አልነቃም ወይም ትክክል አይደለም።");
      return null;
    } else {
      print("Weather API Error: ${response.statusCode}");
      return null;
    }
  }
}