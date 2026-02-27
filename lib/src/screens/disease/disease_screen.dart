import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter_plus/tflite_flutter_plus.dart'; 
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;

class DiseaseScreen extends StatefulWidget {
  const DiseaseScreen({super.key});

  @override
  State<DiseaseScreen> createState() => _DiseaseScreenState();
}

class _DiseaseScreenState extends State<DiseaseScreen> {
  File? _image;
  String _result = "ምስል ይምረጡ ወይም ፎቶ ያንሱ";
  Map<String, String>? _detailedAdvice;
  bool _isLoading = false;
  Interpreter? _interpreter;
  List<String> _labels = [];

  // የእርግጠኝነት ደረጃ (ይህ ገደብ ካልታለፈ ዝርያው የለም ይባላል)
  final double confidenceThreshold = 0.70; 

  @override
  void initState() {
    super.initState();
    _loadModelAndLabels();
  }

  Future<void> _loadModelAndLabels() async {
    try {
      _interpreter = await Interpreter.fromAsset('models/model_unquant.tflite');
      final labelData = await DefaultAssetBundle.of(context)
          .loadString('assets/models/labels.txt');
      
      if (mounted) {
        setState(() {
          _labels = labelData.split('\n').where((s) => s.trim().isNotEmpty).toList();
        });
      }
      debugPrint("AI ሞዴል በተሳካ ሁኔታ ተጭኗል! ✅");
    } catch (e) {
      debugPrint("የመጫን ስህተት: $e");
    }
  }

  List<double> imageToByteListFloat32(img.Image image, int inputSize) {
    var convertedBytes = Float32List(inputSize * inputSize * 3);
    int pixelIndex = 0;
    for (var i = 0; i < inputSize; i++) {
      for (var j = 0; j < inputSize; j++) {
        var pixel = image.getPixel(j, i);
        convertedBytes[pixelIndex++] = pixel.r / 255.0;
        convertedBytes[pixelIndex++] = pixel.g / 255.0;
        convertedBytes[pixelIndex++] = pixel.b / 255.0;
      }
    }
    return convertedBytes.toList();
  }

  Future<void> _analyzeImage(File image) async {
    if (_interpreter == null || _labels.isEmpty) {
      _showSnackBar("AI ሞዴሉ ገና አልተጫነም!", Colors.orange);
      return;
    }

    setState(() {
      _isLoading = true;
      _detailedAdvice = null;
    });

    try {
      final imageData = image.readAsBytesSync();
      img.Image? originalImage = img.decodeImage(imageData);
      if (originalImage == null) return;

      img.Image resizedImage = img.copyResize(originalImage, width: 224, height: 224);
      var inputAsList = imageToByteListFloat32(resizedImage, 224);
      var input = inputAsList.reshape([1, 224, 224, 3]);
      var output = List.filled(1 * _labels.length, 0.0).reshape([1, _labels.length]);

      _interpreter!.run(input, output);

      List<double> results = List<double>.from(output[0]);
      double maxScore = results.reduce((a, b) => a > b ? a : b);
      int maxIndex = results.indexOf(maxScore);

      if (mounted) {
        setState(() {
          // AI ሞዴሉ እርግጠኛ ካልሆነ (ከ 70% በታች)
          if (maxScore < confidenceThreshold) {
            _result = "ዝርያው አልታወቀም";
            _detailedAdvice = {
              "status": "ዝርያው አልተገኘም",
              "description": "ይቅርታ፣ ያሳዩት ምስል በአፑ ውስጥ ከተካተቱት የሰብል ዝርያዎች ጋር አልተመሳሰለም።",
              "steps": "• እባክዎን የሰብሉን ቅጠል ብቻ በቅርብ ርቀት ሆነው በድጋሚ ያንሱ።\n• ምስሉ ጥራት ያለው እና በቂ ብርሃን ያለበት መሆኑን ያረጋግጡ።\n• አፑ በአሁኑ ወቅት ስንዴን፣ በቆሎን እና ቡናን ብቻ ይለያል።",
              "color": "grey"
            };
          } else {
            String rawLabel = _labels[maxIndex];
            String cleanName = rawLabel.replaceFirst(RegExp(r'^\d+\s+'), '').trim();
            _result = cleanName;
            _detailedAdvice = _getDetailedAdvice(cleanName);
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("የምርመራ ስህተት: $e");
      setState(() => _isLoading = false);
    }
  }

  Map<String, String> _getDetailedAdvice(String label) {
    String l = label.toLowerCase();
    if (l.contains("healthy") || l.contains("ጤናማ")) {
      return {
        "status": "ጤናማ ሰብል",
        "description": "ሰብልዎ በጥሩ ጤንነት ላይ ይገኛል። ምንም አይነት የበሽታ ምልክት አልታየም።",
        "steps": "• መደበኛ እንክብካቤዎን ይቀጥሉ።\n• የውሃ እና ማዳበሪያ አጠቃቀምዎን በወቅቱ ያከናውኑ።",
        "color": "green"
      };
    } else if (l.contains("rust") || l.contains("ዋግ")) {
      return {
        "status": "የዋግ በሽታ (Rust)",
        "description": "በቅጠሎች ላይ ብርቱካናማ ወይም ቀይ ነጠብጣቦች ይታያሉ። ይህ በሽታ ምርትን በእጅጉ ይቀንሳል።",
        "steps": "• የተጠቁ ቅጠሎችን ለይተው ያቃጥሉ።\n• የፈንገስ ማጥፊያ (Fungicide) በአስቸኳይ ይጠቀሙ።\n• ለግብርና ባለሙያ ያሳውቁ።",
        "color": "red"
      };
    } else {
      return {
        "status": "የበሽታ ምልክት",
        "description": "በቅጠሉ ላይ የተወሰነ የህመም ምልክት ይታያል፤ ነገር ግን አይነት ለመለየት ጥርጣሬ አለ።",
        "steps": "• ፎቶውን በጠራ ብርሃን በድጋሚ ያንሱ።\n• በአቅራቢያዎ የሚገኝ የግብርና ባለሙያ ያማክሩ።",
        "color": "orange"
      };
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _detailedAdvice = null;
        _result = "ምስል ተመርጧል";
      });
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: GoogleFonts.notoSansEthiopic()),
      backgroundColor: color,
    ));
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: Text("የበሽታ ምርመራ", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            _buildImagePickerArea(),
            const SizedBox(height: 20),
            if (_isLoading) 
              const Center(child: CircularProgressIndicator(color: Colors.green))
            else if (_detailedAdvice != null) 
              _buildDetailedResultCard()
            else 
              _buildSimpleStatusCard(),
            const SizedBox(height: 20),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerArea() {
    return Center(
      child: Container(
        width: 300, height: 250,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
          border: Border.all(color: Colors.green.shade100, width: 3),
        ),
        child: _image == null
            ? Icon(Icons.add_a_photo_outlined, size: 60, color: Colors.green.shade200)
            : ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Image.file(_image!, fit: BoxFit.cover),
              ),
      ),
    );
  }

  Widget _buildSimpleStatusCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Center(
        child: Text(_result, style: GoogleFonts.notoSansEthiopic(color: Colors.grey.shade700)),
      ),
    );
  }

  Widget _buildDetailedResultCard() {
    final advice = _detailedAdvice!;
    Color statusColor;
    
    switch (advice['color']) {
      case 'green': statusColor = Colors.green; break;
      case 'red': statusColor = Colors.red; break;
      case 'orange': statusColor = Colors.orange; break;
      default: statusColor = Colors.grey.shade600;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(advice['color'] == 'grey' ? Icons.help_outline : Icons.assignment_turned_in, color: statusColor),
              const SizedBox(width: 10),
              Expanded(child: Text(advice['status']!, style: GoogleFonts.notoSansEthiopic(fontSize: 18, fontWeight: FontWeight.bold, color: statusColor))),
            ],
          ),
          const Divider(height: 25),
          Text("ማብራሪያ፡", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(advice['description']!, style: GoogleFonts.notoSansEthiopic(height: 1.4)),
          const SizedBox(height: 15),
          Text("መወሰድ ያለባቸው እርምጃዎች፡", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold, color: Colors.green.shade800)),
          const SizedBox(height: 5),
          Text(advice['steps']!, style: GoogleFonts.notoSansEthiopic(height: 1.5, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_image != null && !_isLoading)
          _buildButton("ምርመራ ጀምር", Icons.search, () => _analyzeImage(_image!), isPrimary: true),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSmallButton("ፎቶ አንሳ", Icons.camera_alt, () => _pickImage(ImageSource.camera)),
            const SizedBox(width: 15),
            _buildSmallButton("ጋለሪ", Icons.photo_library, () => _pickImage(ImageSource.gallery)),
          ],
        ),
      ],
    );
  }

  Widget _buildButton(String text, IconData icon, VoidCallback action, {bool isPrimary = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: ElevatedButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(text, style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 55),
          backgroundColor: isPrimary ? Colors.orange.shade800 : Colors.green.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }

  Widget _buildSmallButton(String text, IconData icon, VoidCallback action) {
    return ElevatedButton.icon(
      onPressed: action,
      icon: Icon(icon, size: 18),
      label: Text(text, style: GoogleFonts.notoSansEthiopic(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.green.shade800,
        side: BorderSide(color: Colors.green.shade800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}