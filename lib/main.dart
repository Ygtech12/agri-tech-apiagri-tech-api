import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart'; 
import 'package:permission_handler/permission_handler.dart'; // ፈቃድ ለመጠየቅ

// Screens
import 'src/screens/auth/login_screen.dart';
import 'src/screens/home/home_screen.dart';
import 'src/screens/disease/disease_screen.dart';
import 'src/screens/market/market_screen.dart';
import 'src/screens/soil/soil_test_screen.dart';
import 'src/screens/tracker/tracker_screen.dart';
import 'src/screens/weather/weather_advice_screen.dart';
import 'src/screens/profile/profile_screen.dart'; // መገለጫ ተጨምሯል

// Services
import 'src/services/mongodb_service.dart';
import 'src/services/notification_service.dart';

// 1. ባክግራውንድ ስራ (Background Task Dispatcher)
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // ባክግራውንድ ላይ ሆኖ ኖትፊኬሽን እንዲያሳይ ማስጀመር
      await NotificationService.init();
      
      // እዚህ ጋር ወደፊት የአየር ሁኔታን በየጊዜው ቼክ የሚያደርግ ኮድ መግባት ይችላል
      await NotificationService.showNotification(
        title: "አግሪ-ቴክ ኢትዮጵያ 🚜",
        body: "የአየር ሁኔታ መረጃዎችን በየጊዜው ለመከታተል አፑን ይጠቀሙ።",
      );
    } catch (e) {
      debugPrint("Background Task Error: $e");
    }
    return Future.value(true);
  });
}

void main() async {
  // Flutter ሞተርን ማስጀመር
  WidgetsFlutterBinding.ensureInitialized();

  // 2. ኖትፊኬሽን ማስጀመር እና ፈቃድ መጠየቅ
  await NotificationService.init();
  await Permission.notification.request();

  // 3. ዳታቤዝ ማገናኘት
  try {
    await MongoService.connect();
    debugPrint("ዳታቤዝ በተሳካ ሁኔታ ተገናኝቷል! 🚀");
  } catch (e) {
    debugPrint("የዳታቤዝ ግንኙነት ስህተት: $e");
    // ዳታቤዝ ባይገናኝም አፑ ስራውን እንዲቀጥል (Offline mode ወይንም ስህተት እንዲያሳይ)
  }

  // 4. ባክግራውንድ ስራን ማስጀመር (በየ 3 ሰዓቱ)
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  await Workmanager().registerPeriodicTask(
    "1", 
    "weatherCheckTask",
    frequency: const Duration(hours: 3),
    constraints: Constraints(
      networkType: NetworkType.connected, // ኢንተርኔት ሲኖር ብቻ እንዲሰራ
    ),
  );

  // 5. የተጠቃሚ ሁኔታ (Login Status) ቼክ ማድረግ
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agri-Tech Ethiopia',
      theme: ThemeData(
        // የኢትዮጵያ አረንጓዴ ቀለም
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
        fontFamily: 'NotoSansEthiopic', // የአማርኛ ፎንት
      ),
      
      // መጀመሪያ የሚከፈተው ገጽ
      home: isLoggedIn ? const MainWrapper() : const LoginScreen(),

      // አጠቃላይ የገጾች ዝርዝር
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const MainWrapper(),
        '/disease': (context) => const DiseaseScreen(),
        '/market': (context) => const MarketScreen(),
        '/soil': (context) => const SoilTestScreen(),
        '/tracker': (context) => const TrackerScreen(),
        '/weather': (context) => const WeatherAdviceScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}

// 6. የባክ በተን (Back Button) ጥበቃ
// ተጠቃሚው በስህተት ተጭኖት ከአፑ እንዳይወጣ ሁለት ጊዜ እንዲጫን ያዝዘዋል
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  DateTime? lastPressed;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // በቀጥታ እንዳይወጣ ይከለክላል
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final now = DateTime.now();
        final isEarly = lastPressed == null || 
                         now.difference(lastPressed!) > const Duration(seconds: 2);

        if (isEarly) {
          lastPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ለመውጣት በድጋሚ ይጫኑ (Agri-Tech)'),
              backgroundColor: Color(0xFF2E7D32),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          // ለሁለተኛ ጊዜ ሲጫን አፑን ይዘጋዋል
          Navigator.of(context).pop(); 
        }
      },
      child: const HomeScreen(),
    );
  }
}