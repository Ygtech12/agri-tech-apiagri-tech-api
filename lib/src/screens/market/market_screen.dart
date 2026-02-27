import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String selectedCategory = "ሁሉንም";
  TextEditingController searchController = TextEditingController();
  List<dynamic> allData = []; // ሁሉንም ዳታ ለመያዝ
  List<dynamic> filteredData = []; // ተጣርቶ የሚታየውን ለመያዝ
  bool isLoading = true;

  // Render ላይ የጫንከውን API ሊንክ እዚህ ጋር ተካ
  final String apiUrl = 'https://your-api-name.onrender.com/api/prices';

  @override
  void initState() {
    super.initState();
    fetchMarketData();
    // በፍለጋ ሳጥኑ ላይ ጽሁፍ ሲጻፍ ዳታውን ያጣራል
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    filterData();
  }

  // ከ API መረጃ የሚያመጣ ተግባር
  Future<void> fetchMarketData() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        setState(() {
          allData = json.decode(response.body);
          filteredData = allData;
          isLoading = false;
        });
      } else {
        _useFallback();
      }
    } catch (e) {
      _useFallback();
    }
  }

  void _useFallback() {
    setState(() {
      allData = _getFallbackData();
      filteredData = allData;
      isLoading = false;
    });
  }

  // ዳታውን በካቴጎሪ እና በጽሁፍ ማጣሪያ
  void filterData() {
    setState(() {
      filteredData = allData.where((item) {
        // የሰብል ስም (በቦቱ ዳታ መሰረት 'crop' ነው)
        String name = (item['crop'] ?? "").toString().toLowerCase();
        String search = searchController.text.toLowerCase();
        
        // ካቴጎሪ ማጣሪያ (ካቴጎሪ ከሌለው 'ጥራጥሬ' እንዲል ተደርጓል)
        bool matchCategory = selectedCategory == "ሁሉንም" || (item['cat'] ?? "ጥራጥሬ") == selectedCategory;
        bool matchSearch = name.contains(search);
        
        return matchCategory && matchSearch;
      }).toList();
    });
  }

  List<Map<String, dynamic>> _getFallbackData() {
    return [
      {"crop": "ጤፍ (ነጭ)", "price": "13,500", "source": "ECX", "unit": "ኩንታል", "trend": "up", "cat": "ጥራጥሬ", "date": "2024-05-20"},
      {"crop": "በቆሎ", "price": "4,100", "source": "ECX", "unit": "ኩንታል", "trend": "down", "cat": "ጥራጥሬ", "date": "2024-05-20"},
      {"crop": "ቡና", "price": "280", "source": "Jimma", "unit": "ኪሎ", "trend": "up", "cat": "ቅባት", "date": "2024-05-20"},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      appBar: AppBar(
        title: Text("የገበያ ዋጋ", 
          style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: isLoading 
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)))
              : RefreshIndicator(
                  onRefresh: fetchMarketData,
                  child: filteredData.isEmpty 
                    ? const Center(child: Text("ምንም መረጃ አልተገኘም"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredData.length,
                        itemBuilder: (context, index) => _buildMarketCard(filteredData[index]),
                      ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: "ሰብል ፈልግ...",
              prefixIcon: const Icon(Icons.search, color: Colors.green),
              filled: true,
              fillColor: const Color(0xFFF1F1F1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ["ሁሉንም", "ጥራጥሬ", "ቅባት", "አትክልት"].map((cat) {
                bool isSelected = selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat, style: GoogleFonts.notoSansEthiopic(fontSize: 12)),
                    selected: isSelected,
                    selectedColor: const Color(0xFF2E7D32),
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                    onSelected: (val) {
                      setState(() => selectedCategory = cat);
                      filterData();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketCard(Map item) {
    // ቦቱ ላይ 'trend' ከሌለ በነባሪ 'up' እንዲሆን
    bool isUp = (item['trend'] ?? 'up') == 'up';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          Container(
            height: 50, width: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.inventory_2_outlined, color: Color(0xFF2E7D32)),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['crop'] ?? "ያልታወቀ", 
                  style: GoogleFonts.notoSansEthiopic(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("${item['source'] ?? 'ECX'} | ${item['date'] ?? ''}", 
                  style: GoogleFonts.notoSansEthiopic(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("${item['price']} ብር", 
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green[800])),
              Row(
                children: [
                  Icon(isUp ? Icons.trending_up : Icons.trending_down, 
                    size: 14, color: isUp ? Colors.green : Colors.red),
                  const SizedBox(width: 4),
                  Text(isUp ? "ጨምሯል" : "ቀንሷል", 
                    style: GoogleFonts.notoSansEthiopic(fontSize: 11, color: isUp ? Colors.green : Colors.red)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}