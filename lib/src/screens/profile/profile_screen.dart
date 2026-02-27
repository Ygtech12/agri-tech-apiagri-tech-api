import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ዳታውን ለማንበብ
import '../../services/mongodb_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  
  // 1. ከ SharedPreferences እና ከ MongoDB የተጠቃሚውን መረጃ የማምጣት ተግባር
  Future<Map<String, dynamic>?> _getUserProfile() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      // በሎጊን ሰዓት 'userPhone' በሚል ቁልፍ የተቀመጠውን ስልክ ቁጥር ያመጣል
      String? loggedInPhone = prefs.getString('userPhone');

      if (loggedInPhone != null) {
        await MongoService.connect();
        final user = await MongoService.usersCollection.findOne({"phone": loggedInPhone});
        return user;
      }
      return null;
    } catch (e) {
      debugPrint("Profile Error: $e");
      return null;
    }
  }

  // 2. Logout ሲያደርግ የነበረውን ዳታ የማጥፊያ ተግባር
  Future<void> _handleLogout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('userPhone'); // ስልኩን ከሜሞሪ ያጠፋል
    
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        title: Text("መገለጫ", style: GoogleFonts.notoSansEthiopic(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => _showLogoutDialog(context),
          )
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _getUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Text("የተጠቃሚ መረጃ አልተገኘም!", style: GoogleFonts.notoSansEthiopic()),
            );
          }

          final userData = snapshot.data!;
          String name = userData['fullName'] ?? "ገበሬ";
          String location = userData['location'] ?? "አድራሻ አልተጠቀሰም";
          String crop = userData['mainCrop'] ?? "አልተጠቀሰም";
          String phone = userData['phone'] ?? "-";
          String? profilePic = userData['profilePic'];

          return Column(
            children: [
              // Header ክፍል
              Container(
                padding: const EdgeInsets.symmetric(vertical: 30),
                decoration: const BoxDecoration(
                  color: Color(0xFF2E7D32),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.white,
                        backgroundImage: profilePic != null ? NetworkImage(profilePic) : null,
                        child: profilePic == null 
                            ? const Icon(Icons.person, size: 65, color: Colors.grey) 
                            : null,
                      ),
                      const SizedBox(height: 15),
                      Text(name, style: GoogleFonts.notoSansEthiopic(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on, color: Colors.white70, size: 16),
                          const SizedBox(width: 5),
                          Text(location, style: GoogleFonts.notoSansEthiopic(color: Colors.white70, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 25),

              // አማራጮች ዝርዝር
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildProfileOption(Icons.agriculture, "የሚመረት ሰብል", crop),
                    _buildProfileOption(Icons.phone, "ስልክ ቁጥር", phone),
                    _buildProfileOption(Icons.language, "ቋንቋ መቀየሪያ", "አማርኛ"),
                    _buildProfileOption(Icons.notifications_active_outlined, "ማሳወቂያዎች", "በርቷል"),
                    _buildProfileOption(Icons.info_outline, "ስለ አፑ (About App)", "v 1.0.0"),
                    
                    const SizedBox(height: 20),
                    
                    Card(
                      elevation: 0,
                      color: Colors.red.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(color: Colors.red.shade100)
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: Text("ውጣ (Logout)", style: GoogleFonts.notoSansEthiopic(color: Colors.red, fontWeight: FontWeight.bold)),
                        onTap: () => _showLogoutDialog(context),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("መውጫ", style: GoogleFonts.notoSansEthiopic()),
        content: Text("በእርግጥ መውጣት ይፈልጋሉ?", style: GoogleFonts.notoSansEthiopic()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("አይ", style: GoogleFonts.notoSansEthiopic(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => _handleLogout(context), // መረጃውን አጥፍቶ ይወጣል
            child: Text("አዎ ውጣ", style: GoogleFonts.notoSansEthiopic(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String title, String trailing) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200)
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          radius: 18,
          child: Icon(icon, color: const Color(0xFF2E7D32), size: 20),
        ),
        title: Text(title, style: GoogleFonts.notoSansEthiopic(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(trailing, style: GoogleFonts.notoSansEthiopic(color: Colors.grey, fontSize: 13)),
            const SizedBox(width: 5),
            const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}