import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// Import services
import '../../services/weather_service.dart';
import '../../services/mongodb_service.dart'; 
import '../../services/notification_service.dart'; // ኖትፊኬሽን ሰርቪስ

// Screens
import '../market/market_screen.dart';
import '../disease/disease_screen.dart';
import '../soil/soil_test_screen.dart'; 
import '../profile/profile_screen.dart'; 
import '../tracker/tracker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>(); 

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeBody(onNavigate: _changePage, scaffoldKey: _scaffoldKey),        
      const MarketScreen(),    
      const TrackerScreen(), 
      const DiseaseScreen(),   
      const SoilTestScreen(), 
    ];
  }

  void _changePage(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, 
      drawer: _buildSidebar(context),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _changePage,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: "ዋና ገጽ"),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), label: "ገበያ"),
          BottomNavigationBarItem(icon: Icon(Icons.track_changes_outlined), label: "መከታተያ"),
          BottomNavigationBarItem(icon: Icon(Icons.camera_rounded), label: "ምርመራ"),
          BottomNavigationBarItem(icon: Icon(Icons.science_outlined), label: "አፈር"),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF2E7D32)),
            accountName: Text("አግሪ-ቴክ ኢትዮጵያ", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
            accountEmail: const Text("የገበሬው ረዳት"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.agriculture, color: Color(0xFF2E7D32), size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text("መገለጫ", style: GoogleFonts.notoSansEthiopic()),
            onTap: () { 
              Navigator.pop(context); 
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text("ሴቲንግ", style: GoogleFonts.notoSansEthiopic()),
            onTap: () { Navigator.pop(context); },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text("ውጣ", style: GoogleFonts.notoSansEthiopic(color: Colors.red)),
            onTap: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class HomeBody extends StatefulWidget {
  final Function(int) onNavigate;
  final GlobalKey<ScaffoldState> scaffoldKey;
  const HomeBody({super.key, required this.onNavigate, required this.scaffoldKey});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  String temp = "--";
  String desc = "በመጫን ላይ...";
  String humidity = "--";
  String cityName = "ሎኬሽን በመፈለግ ላይ...";
  bool isLoadingWeather = true;

  IconData _getWeatherIcon(String description) {
    String d = description.toLowerCase();
    if (d.contains("rain") || d.contains("ዝናብ")) return Icons.umbrella_rounded;
    if (d.contains("cloud") || d.contains("ደመና")) return Icons.cloud_rounded;
    if (d.contains("clear") || d.contains("ፀሐይ")) return Icons.wb_sunny_rounded;
    return Icons.wb_cloudy_rounded;
  }

  @override
  void initState() {
    super.initState();
    _initLocationAndWeather(); 
  }

  Future<void> _initLocationAndWeather() async {
    try {
      Position position = await _determinePosition();
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      
      if (mounted) {
        setState(() {
          cityName = placemarks[0].locality ?? placemarks[0].subAdministrativeArea ?? "ኢትዮጵያ";
        });
      }
      _loadWeatherByCoords(position.latitude, position.longitude);
    } catch (e) {
      if (mounted) {
        setState(() {
          cityName = "ሎኬሽን አልተገኘም";
          isLoadingWeather = false;
        });
      }
    }
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Location services disabled.');
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return Future.error('Denied');
    }
    return await Geolocator.getCurrentPosition();
  }

  Future<void> _loadWeatherByCoords(double lat, double lon) async {
    final data = await WeatherService.fetchWeatherByLocation(lat, lon);
    if (data != null && mounted) {
      setState(() {
        temp = "${data['main']['temp'].toStringAsFixed(1)}°C";
        desc = data['weather'][0]['description'];
        humidity = "${data['main']['humidity']}%";
        isLoadingWeather = false;
      });

      // እውነተኛ የአየር ፀባይ ኖትፊኬሽን እዚህ ይላካል
      await NotificationService.showWeatherNotification(
        city: cityName,
        temp: temp,
        desc: desc,
      );
    }
  }

  Future<Map<String, dynamic>?> _getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? phone = prefs.getString('userPhone');
    if (phone != null) {
      return await MongoService.usersCollection.findOne({"phone": phone});
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _getUserData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.green));
        }

        final userData = snapshot.data;
        final String fullName = userData?['fullName'] ?? "ገበሬ";
        final String firstLetter = fullName.isNotEmpty ? fullName[0] : "ገ";

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFF2E7D32),
            elevation: 0,
            toolbarHeight: 90,
            leading: IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => widget.scaffoldKey.currentState?.openDrawer(),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(firstLetter, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("ጤና ይስጥልኝ 👋", style: GoogleFonts.notoSansEthiopic(color: Colors.white70, fontSize: 12)),
                    Text(fullName, style: GoogleFonts.notoSansEthiopic(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_active_outlined, color: Colors.white),
                onPressed: () { /* ወደ ኖትፊኬሽን ዝርዝር ገጽ */ },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildModernWeatherCard(),
                const SizedBox(height: 25),
                Row(
                  children: [
                    _buildActionCard("የዋጋ ዝርዝር", "ዕለታዊ ዋጋ", Icons.show_chart, Colors.orange, () => widget.onNavigate(1)),
                    const SizedBox(width: 15),
                    _buildActionCard("በሽታ ምርመራ", "በ AI ይመርምሩ", Icons.camera_alt, Colors.blue, () => widget.onNavigate(3)),
                  ],
                ),
                const SizedBox(height: 20),
                _buildActionCardFull("የእፅዋት እድገት", "እድገቱን ይከታተሉ", Icons.track_changes_outlined, Colors.green, () => widget.onNavigate(2)),
                const SizedBox(height: 15),
                _buildActionCardFull("የአፈር ምርመራ", "ለምነት ያረጋግጡ", Icons.science_outlined, Colors.brown, () => widget.onNavigate(4)),
                const SizedBox(height: 25),
                _buildTipsCard(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernWeatherCard() {
    return Container(
      width: double.infinity,
      height: 170,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white70, size: 14),
                    const SizedBox(width: 5),
                    Text(cityName, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                isLoadingWeather 
                ? const CircularProgressIndicator(color: Colors.white)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(temp, style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold)),
                      Text(desc.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      Text("እርጥበት: $humidity", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
              ],
            ),
            if (!isLoadingWeather)
              Icon(_getWeatherIcon(desc), color: Colors.white.withOpacity(0.8), size: 70),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, String subTitle, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 18, child: Icon(icon, color: color, size: 20)),
              const SizedBox(height: 12),
              Text(title, style: GoogleFonts.notoSansEthiopic(fontSize: 14, fontWeight: FontWeight.bold)),
              Text(subTitle, style: GoogleFonts.notoSansEthiopic(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCardFull(String title, String subTitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade100)),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.notoSansEthiopic(fontSize: 14, fontWeight: FontWeight.bold)),
                Text(subTitle, style: GoogleFonts.notoSansEthiopic(fontSize: 11, color: Colors.grey)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: Colors.orange),
          const SizedBox(width: 15),
          Expanded(child: Text("ለተሻለ ምርት ሰብልዎን በየጊዜው ይከታተሉ!", style: GoogleFonts.notoSansEthiopic(fontSize: 12, color: Colors.orange.shade900))),
        ],
      ),
    );
  }
}