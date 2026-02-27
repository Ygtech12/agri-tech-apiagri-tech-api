import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ማሳሰቢያ፡ እውነተኛ API Key ሲኖርህ እዚህ ትቀይረዋለህ
  static const String apiUrl = "https://api.example.com/v1/agriculture/prices/ethiopia";

  static Future<List<dynamic>> fetchMarketPrices() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        // APIው ባይሰራ ለሙከራ የሚሆን ዳታ (Fallback)
        return [
          {"name": "ጤፍ (ነጭ)", "price": "13,200", "location": "አዲስ አበባ", "trend": "up"},
          {"name": "ስንዴ", "price": "5,400", "location": "ባህር ዳር", "trend": "down"}
        ];
      }
    } catch (e) {
      print("የ API ስህተት: $e");
      return [];
    }
  }
}