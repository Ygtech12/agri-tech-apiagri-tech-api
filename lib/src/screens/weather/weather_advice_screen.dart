import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WeatherAdviceScreen extends StatelessWidget {
  // እነዚህ ዳታዎች ከሆም ስክሪን ወይም ከ API ይመጣሉ
  final String condition;
  final double temperature;
  final int humidity;

  const WeatherAdviceScreen({
    super.key, 
    this.condition = "ደመናማ", 
    this.temperature = 26.0,
    this.humidity = 40,
  });

  // ለገበሬው የሚሰጥ ዝርዝር ምክር
  Map<String, String> _getSmartAdvice(String cond, double temp) {
    if (cond.contains("Rain") || cond.contains("ዝናብ")) {
      return {
        "title": "ጥንቃቄ፡ ዝናብ ይጠበቃል!",
        "desc": "ዛሬ ዝናብ ስለሚጠበቅ ማዳበሪያ ወይም ፀረ-ተባይ መድኃኒት አይንሰንሱ፤ በዝናብ ሊታጠብ ስለሚችል። ማሳዎ የጎርፍ መውጫ መኖሩን ያረጋግጡ።",
        "icon": "🌧️",
        "color": "blue"
      };
    } else if (temp > 30) {
      return {
        "title": "ከፍተኛ ሙቀት!",
        "desc": "ከፍተኛ ሙቀት ስላለ እፅዋቱ እንዳይጠወልጉ በማለዳ ወይም በማታ በደንብ ያጠጡ። ለከብቶችም መጠለያና ውሃ ያቅርቡ።",
        "icon": "☀️",
        "color": "orange"
      };
    } else if (cond.contains("Cloud") || cond.contains("ደመና")) {
      return {
        "title": "ለስራ አመቺ ቀን!",
        "desc": "አየሩ ደመናማና ቀዝቃዛ ስለሆነ ለኩትኳቶ፣ ለአረም ወይም ለተከላ ስራዎች በጣም አመቺ ነው።",
        "icon": "☁️",
        "color": "grey"
      };
    }
    return {
      "title": "መልካም የአየር ሁኔታ",
      "desc": "አየሩ ለተለመደው የእርሻ ስራዎ ምቹ ነው። ሰብልዎን መከታተልዎን ይቀጥሉ።",
      "icon": "✅",
      "color": "green"
    };
  }

  @override
  Widget build(BuildContext context) {
    final advice = _getSmartAdvice(condition, temperature);
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("የአየር ሁኔታና ምክር", style: GoogleFonts.notoSansEthiopic()),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // የላይኛው የአየር ሁኔታ ማሳያ ካርድ
            _buildWeatherHeader(),
            
            const SizedBox(height: 20),
            
            // የብልህ ምክር ክፍል
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: _getBgColor(advice['color']!),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: _getBorderColor(advice['color']!), width: 1.5),
                ),
                child: Column(
                  children: [
                    Text(advice['icon']!, style: const TextStyle(fontSize: 50)),
                    const SizedBox(height: 15),
                    Text(
                      advice['title']!,
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 22, 
                        fontWeight: FontWeight.bold,
                        color: Colors.black87
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      advice['desc']!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.notoSansEthiopic(
                        fontSize: 16, 
                        height: 1.6,
                        color: Colors.black54
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloudy_snowing, size: 80, color: Colors.white),
          const SizedBox(height: 10),
          Text(
            "${temperature.toInt()}°C",
            style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            condition,
            style: GoogleFonts.notoSansEthiopic(fontSize: 20, color: Colors.white70),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _infoTile(Icons.water_drop, "$humidity%", "እርጥበት"),
              const SizedBox(width: 30),
              _infoTile(Icons.wind_power, "12 km/h", "ንፋስ"),
            ],
          )
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white60, size: 20),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.notoSansEthiopic(color: Colors.white60, fontSize: 12)),
      ],
    );
  }

  Color _getBgColor(String color) {
    if (color == "blue") return Colors.blue.shade50;
    if (color == "orange") return Colors.orange.shade50;
    if (color == "grey") return Colors.grey.shade50;
    return Colors.green.shade50;
  }

  Color _getBorderColor(String color) {
    if (color == "blue") return Colors.blue.shade200;
    if (color == "orange") return Colors.orange.shade200;
    if (color == "grey") return Colors.grey.shade200;
    return Colors.green.shade200;
  }
}