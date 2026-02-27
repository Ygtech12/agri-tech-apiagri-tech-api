import 'package:mongo_dart/mongo_dart.dart';
import 'package:flutter/foundation.dart';

class MongoService {
  static Db? _db; // እንዲጠፋ (null) ሊሆን የሚችል
  static late DbCollection cropCollection;
  static late DbCollection usersCollection;

  static Future<void> connect() async {
    // 1. መጀመሪያ ግንኙነቱ መኖሩን ቼክ ማድረግ
    if (_db != null && _db!.isConnected) {
      debugPrint("ዳታቤዙ አስቀድሞ ተገናኝቷል! 🟢");
      return;
    }

    try {
      _db = await Db.create("mongodb+srv://gosayedesta78_db_user:dErnUVTejGDx7EJf@cluster0.mgoswzg.mongodb.net/agri_tech_db?retryWrites=true&w=majority");
      
      // 2. ግንኙነቱ እስኪከፈት መጠበቅ
      await _db!.open();
      
      cropCollection = _db!.collection('crops'); 
      usersCollection = _db!.collection('users');
      
      debugPrint("ዳታቤዙ አዲስ ግንኙነት ፈጥሯል! ✅");
    } catch (e) {
      debugPrint("የዳታቤዝ ስህተት (Connect): $e");
      // አስፈላጊ ከሆነ ስህተቱን ወደ ፊት መላክ
      rethrow; 
    }
  }

  // 3. መረጃን ለመላክ ከመሞከርህ በፊት ግንኙነቱን እርግጠኛ የሚያደርግ ፈንክሽን
  static Future<void> saveFarmer(Map<String, dynamic> data) async {
    try {
      await connect(); // መጀመሪያ ግንኙነቱን አረጋግጥ
      await usersCollection.insertOne(data);
      debugPrint("መረጃው በዳታቤዝ ተቀምጧል! 💾");
    } catch (e) {
      debugPrint("መረጃ ሲቀመጥ ስህተት ተፈጠረ: $e");
    }
  }

  // 4. ለሎጊን ወይም ለፍለጋ የምትጠቀመው ከሆነ ይህንን ጌተር መጠቀም ትችላለህ
  static Db get database => _db!;
}