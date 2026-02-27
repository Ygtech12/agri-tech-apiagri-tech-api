import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final ImagePicker _picker = ImagePicker();
  List<Map<String, dynamic>> _growthLogs = [];
  Database? _database;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initDatabase().then((_) => _loadData());
  }

  // 1. ዳታቤዝ ማስጀመር
  Future<void> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final String pathString = path.join(dbPath, 'crop_tracker.db');

    _database = await openDatabase(
      pathString,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE growth_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT, imagePath TEXT, note TEXT)',
        );
      },
    );
  }

  // 2. ዳታውን ከዳታቤዝ መጫን
  Future<void> _loadData() async {
    if (_database == null) return;
    final List<Map<String, dynamic>> maps = await _database!.query('growth_logs', orderBy: 'id DESC');
    
    setState(() {
      _growthLogs = maps;
      _isLoading = false;
    });
  }

  // 3. ፎቶ አንስቶ ዳታቤዝ ውስጥ ማስቀመጥ
  Future<void> _takeCropPhoto() async {
    final TextEditingController noteController = TextEditingController();

    // መጀመሪያ ማስታወሻ እንዲጽፍ መጠየቅ
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("ማስታወሻ", style: GoogleFonts.notoSansEthiopic()),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(hintText: "ስለ ሰብሉ ሁኔታ አጭር ማስታወሻ ይጻፉ..."),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ይቅር")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ቀጥል"),
          ),
        ],
      ),
    );

    final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    
    if (photo != null) {
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final File savedImage = await File(photo.path).copy('${directory.path}/$fileName');

      // ዳታቤዝ ውስጥ መመዝገብ
      await _database!.insert('growth_logs', {
        'date': DateTime.now().toIso8601String(),
        'imagePath': savedImage.path,
        'note': noteController.text.isEmpty ? "የሰብል ሁኔታ ምልከታ" : noteController.text,
      });

      _loadData(); // ዝርዝሩን ማደስ
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("የእድገት መረጃው በቋሚነት ተመዝግቧል! ✅"), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("የሰብል እድገት መከታተያ", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _growthLogs.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _growthLogs.length,
                        itemBuilder: (context, index) => _buildGrowthCard(_growthLogs[index]),
                      ),
              ),
            ],
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _takeCropPhoto,
        backgroundColor: Colors.green.shade700,
        icon: const Icon(Icons.add_a_photo, color: Colors.white),
        label: Text("አዲስ ምልከታ", style: GoogleFonts.notoSansEthiopic(color: Colors.white)),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.green.shade50,
      child: Row(
        children: [
          Icon(Icons.timeline, color: Colors.green.shade800),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "የሰብልዎን ታሪክ ያስቀምጡ - የዳታ ብዛት: ${_growthLogs.length}",
              style: GoogleFonts.notoSansEthiopic(fontSize: 13, color: Colors.green.shade900, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.eco_outlined, size: 100, color: Colors.green.shade100),
          const SizedBox(height: 15),
          Text("ገና ምንም መረጃ አልተመዘገበም", style: GoogleFonts.notoSansEthiopic(color: Colors.grey, fontSize: 16)),
          Text("ምልከታ ለመጀመር የፎቶ ምልክቱን ይጫኑ", style: GoogleFonts.notoSansEthiopic(color: Colors.grey.shade400, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildGrowthCard(Map<String, dynamic> log) {
    DateTime dt = DateTime.parse(log['date']);
    String formattedDate = "${dt.day}/${dt.month}/${dt.year}";

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.file(File(log['imagePath']), height: 250, width: double.infinity, fit: BoxFit.cover),
              ),
              Positioned(
                top: 15, right: 15,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                  child: Text(formattedDate, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.notes, size: 18, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        log['note'],
                        style: GoogleFonts.notoSansEthiopic(fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  "የምልከታ ሰዓት፡ ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}",
                  style: GoogleFonts.notoSansEthiopic(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}