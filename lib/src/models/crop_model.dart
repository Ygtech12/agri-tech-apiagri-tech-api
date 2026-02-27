class CropData {
  final String name;
  final String price;
  final String unit;

  CropData({required this.name, required this.price, required this.unit});

  // ከ MongoDB (JSON) ወደ Flutter Object ለመቀየር
  factory CropData.fromJson(Map<String, dynamic> json) {
    return CropData(
      name: json['name'],
      price: json['price'],
      unit: json['unit'],
    );
  }
}