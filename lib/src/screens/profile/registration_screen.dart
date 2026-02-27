import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/mongodb_service.dart';
import '../home/home_screen.dart';

class FarmerRegistrationScreen extends StatefulWidget {
  const FarmerRegistrationScreen({super.key});

  @override
  State<FarmerRegistrationScreen> createState() => _FarmerRegistrationScreenState();
}

class _FarmerRegistrationScreenState extends State<FarmerRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  File? _profileImage;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _selectedCrop = 'ቡና';
  final List<String> _crops = ['ቡና', 'ጤፍ', 'ስንዴ', 'በቆሎ', 'ገብስ', 'ሌሎች'];

  // ምስል ለመምረጥ
  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 50,
      );
      if (image != null) {
        setState(() => _profileImage = File(image.path));
      }
    } catch (e) {
      debugPrint("ምስል መውሰድ አልተቻለም: $e");
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("የፕሮፋይል ፎቶ", style: GoogleFonts.notoSansEthiopic(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: Text("ከጋላሪ ምረጥ", style: GoogleFonts.notoSansEthiopic()),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.green),
              title: Text("በካሜራ አንሳ", style: GoogleFonts.notoSansEthiopic()),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ዋናው መረጃን የማስቀመጫ ፋንክሽን
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        await MongoService.connect();

        // እዚህ ጋር በግልጽ ወደ String መቀየራቸውን እናረጋግጥ
        final String phone = _phoneController.text.trim();
        final String fullName = _nameController.text.trim();
        final String location = _locationController.text.trim();
        final String password = _passwordController.text.trim();
        final String crop = _selectedCrop.toString(); // ሰብሉን ወደ String ቀይረው

        final Map<String, dynamic> userData = {
          "fullName": fullName,
          "phone": phone,
          "location": location,
          "mainCrop": crop,
          "password": password,
          "createdAt": DateTime.now().toIso8601String(),
        };

        final result = await MongoService.usersCollection.insertOne(userData);

        // በ result ቼክ በሚደረግበት ጊዜ የሚመጣውን ስህተት ለማስቀረት
        if (result.ok == 1.0 || result.id != null) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          
          // እዚህ ጋር የሚቀመጡት እሴቶች String መሆናቸውን ያረጋግጡ
          await prefs.setBool('isLoggedIn', true);
          await prefs.setString('userPhone', phone);
          await prefs.setString('userName', fullName);

          if (!mounted) return;
          
          _showSnackBar('በተሳካ ሁኔታ ተመዝግበዋል! ✅', Colors.green);

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        } else {
          _showSnackBar('መረጃውን ማስቀመጥ አልተቻለም!', Colors.orange);
        }
      } catch (e) {
        debugPrint("Registration Error: $e");
        // ስህተቱን በዝርዝር ለማየት
        _showSnackBar('የምዝገባ ስህተት፡ ${e.toString()}', Colors.red);
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: GoogleFonts.notoSansEthiopic()), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("የገበሬ መመዝገቢያ", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.green.shade50,
                        backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                        child: _profileImage == null 
                            ? const Icon(Icons.person, size: 60, color: Colors.green) 
                            : null,
                      ),
                      const Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.green,
                          child: Icon(Icons.add_a_photo, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              
              _buildLabel("ሙሉ ስም"),
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration("ስምዎን ያስገቡ", Icons.person_outline),
                validator: (value) => value!.isEmpty ? "እባክዎን ስምዎን ያስገቡ" : null,
              ),
              const SizedBox(height: 20),

              _buildLabel("ስልክ ቁጥር"),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration("09...", Icons.phone_android),
                validator: (value) => value!.length < 10 ? "ትክክለኛ ስልክ ቁጥር ያስገቡ" : null,
              ),
              const SizedBox(height: 20),

              _buildLabel("የይለፍ ቃል"),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: _inputDecoration("የይለፍ ቃል ይምረጡ", Icons.lock_outline),
                validator: (value) => value!.length < 4 ? "ቢያንስ 4 ፊደላት ያስገቡ" : null,
              ),
              
              const SizedBox(height: 20),
              _buildLabel("ብዛት የሚያመርቱት ሰብል"),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCrop,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.green),
                    items: _crops.map((String crop) {
                      return DropdownMenuItem(
                        value: crop,
                        child: Text(crop, style: GoogleFonts.notoSansEthiopic()),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() => _selectedCrop = newValue!);
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: _isSaving 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("መረጃዬን መዝግብ", style: GoogleFonts.notoSansEthiopic(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(text, style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.w600, fontSize: 15)),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.green),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
    );
  }
}