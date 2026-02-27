import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';

class SoilTestScreen extends StatefulWidget {
  const SoilTestScreen({super.key});

  @override
  State<SoilTestScreen> createState() => _SoilTestScreenState();
}

class _SoilTestScreenState extends State<SoilTestScreen> {
  // ምርጫዎችን ለመያዝ
  String _selectedSoil = "ጥቁር አፈር (Black Soil)";
  String _selectedCrop = "ጤፍ (Teff)";
  double _landSize = 1.0;
  String _recommendation = "ምርጫዎን ያስገቡና 'ምክር አግኝ' የሚለውን ይጫኑ።";
  bool _showResult = false;

  // ዳታ (ለማሳያ ያህል የተቀመጠ ሎጂክ)
  final List<String> _soils = ["ጥቁር አፈር (Black Soil)", "ቀይ አፈር (Red Soil)", "ደለል አፈር (Silt Soil)"];
  final List<String> _crops = ["ጤፍ (Teff)", "ስንዴ (Wheat)", "በቆሎ (Maize)", "ቡና (Coffee)"];

  void _calculateFertilizer() {
    setState(() {
      _showResult = true;
      // ቀላል ሎጂክ፡ በሄክታር 100kg Urea እና 50kg DAP እንደ መነሻ
      double urea = 100 * _landSize;
      double dap = 50 * _landSize;
      
      if (_selectedSoil.contains("ጥቁር")) {
        urea += 20; // ጥቁር አፈር ተጨማሪ ናይትሮጅን ሊፈልግ ይችላል
      }

      _recommendation = "ለመረጡት የ$_selectedCrop ሰብል እና የ$_selectedSoil አይነት በ ${_landSize} ሄክታር መሬት ላይ:\n\n"
          "• ${urea.toStringAsFixed(1)} ኪ.ግ ዩሪያ (Urea)\n"
          "• ${dap.toStringAsFixed(1)} ኪ.ግ ዳፕ (DAP) እንዲጠቀሙ ይመከራል።";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primaryGreen,
        title: Text(
          "Soil & Fertilizer",
          style: GoogleFonts.notoSansEthiopic(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "የአፈር ምርመራና ማዳበሪያ ምክር",
              style: GoogleFonts.notoSansEthiopic(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              "ተገቢውን የማዳበሪያ መጠን ለመወሰን መረጃዎችን በትክክል ያስገቡ።",
              style: GoogleFonts.notoSansEthiopic(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 25),

            // 1. የአፈር አይነት መምረጫ
            _buildDropdownCard("የአፈር አይነት", _selectedSoil, Icons.landscape, _soils, (val) {
              setState(() => _selectedSoil = val!);
            }),

            // 2. የሰብል አይነት መምረጫ
            _buildDropdownCard("የሰብል አይነት", _selectedCrop, Icons.grain, _crops, (val) {
              setState(() => _selectedCrop = val!);
            }),

            // 3. የመሬት ስፋት (Slider)
            _buildLandSizeCard(),

            const SizedBox(height: 30),

            // 4. ውጤት ማግኛ በተን
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _calculateFertilizer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  "ምክር አግኝ",
                  style: GoogleFonts.notoSansEthiopic(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // 5. የውጤት ካርድ
            if (_showResult) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard(String title, String value, IconData icon, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen),
          const SizedBox(width: 15),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)))).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandSizeCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.straighten, color: AppColors.primaryGreen),
              const SizedBox(width: 15),
              Text("የመሬት ስፋት: ${_landSize.toStringAsFixed(1)} ሄክታር", style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: _landSize,
            min: 0.5,
            max: 10.0,
            divisions: 19,
            activeColor: AppColors.primaryGreen,
            onChanged: (val) => setState(() => _landSize = val),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.blue),
              const SizedBox(width: 10),
              Text("የባለሙያ ምክር ውጤት", style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 25),
          Text(
            _recommendation,
            style: GoogleFonts.notoSansEthiopic(fontSize: 15, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}