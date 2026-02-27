import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import '../../services/mongodb_service.dart'; 
import '../home/home_screen.dart'; 
import '../profile/registration_screen.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController(); 
  bool _isLoading = false;
  bool _obscureText = true;

  // መግቢያውን የመፈተሽ እና መረጃን ሴቭ የማድረግ ተግባር
Future<void> _handleLogin() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      _showSnackBar("እባክዎን ስልክ እና የይለፍ ቃል ያስገቡ", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // *** ወሳኝ ማስተካከያ 1: መጀመሪያ ግንኙነቱ መኖሩን ማረጋገጥ ***
      await MongoService.connect(); 

      // 1. ዳታቤዝ ውስጥ ተጠቃሚውን መፈለግ
      final user = await MongoService.usersCollection.findOne({
        "phone": phone,
        "password": password, 
      });

      if (!mounted) return;

      if (user != null) {
        // MongoDB የሚሰጠው '_id' (ObjectId) ወደ String ካልተቀየረ ስህተት ይፈጥራል
        if (user['_id'] != null) {
          user['_id'] = user['_id'].toString();
        }

        // --- ሎጊን መረጃን በስልኩ ላይ ሴቭ የማድረግ ሂደት ---
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userPhone', phone);
        await prefs.setString('userName', user['fullName'] ?? "ገበሬ");

        if (!mounted) return;

        _showSnackBar("እንኳን ደህና መጡ ${user['fullName']}!", Colors.green);
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        // ተጠቃሚው ካልተገኘ
        final phoneExists = await MongoService.usersCollection.findOne({"phone": phone});
        String errorMessage = phoneExists == null 
            ? "ይህ ስልክ ቁጥር አልተመዘገበም!" 
            : "የይለፍ ቃል ስህተት ነው!";

        _showSnackBar(errorMessage, Colors.red);
      }
    } catch (e) {
      debugPrint("Login Error: $e");
      // "No master connection" የሚለውን ስህተት እዚህ ጋር ይይዘዋል
      _showSnackBar("የመግባት ስህተት፡ ግንኙነት የለም። ኢንተርኔትዎን ያረጋግጡ!", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.notoSansEthiopic()), 
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              
              // የአፑ ሎጎ
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  height: 120,
                  width: 120,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(Icons.agriculture, size: 80, color: Colors.green.shade800);
                  },
                ),
              ),
              
              const SizedBox(height: 20),
              Text("እንኳን ደህና መጡ", 
                style: GoogleFonts.notoSansEthiopic(fontSize: 24, fontWeight: FontWeight.bold)),
              Text("ወደ ግብርና መረጃ መተግበሪያ ይግቡ", 
                style: GoogleFonts.notoSansEthiopic(color: Colors.grey)),
              
              const SizedBox(height: 40),
              
              // የስልክ ቁጥር
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: "ስልክ ቁጥር",
                  hintText: "09...",
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 20),
              
              // የይለፍ ቃል
              TextField(
                controller: _passwordController,
                obscureText: _obscureText,
                decoration: InputDecoration(
                  labelText: "የይለፍ ቃል",
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscureText = !_obscureText),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // የመግቢያ በተን
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade800,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 2,
                ),
                child: _isLoading 
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text("ግባ", style: GoogleFonts.notoSansEthiopic(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              
              const SizedBox(height: 25),
              
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context, MaterialPageRoute(builder: (context) => const FarmerRegistrationScreen())
                  );
                },
                child: Text("አዲስ ተጠቃሚ ነዎት? ይመዝገቡ", 
                  style: GoogleFonts.notoSansEthiopic(color: Colors.green.shade900, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}