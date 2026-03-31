class User {
  final String id;
  final String phone;
  final bool isVerified;

  User({required this.id, required this.phone, required this.isVerified});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      phone: json['phone'],
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
    );
  }
}

class Business {
  final String id;
  final String type;
  final String name;
  final String? about;
  final String? subCategory;
  final List<Amenity> amenities;

  Business({
    required this.id,
    required this.type,
    required this.name,
    this.about,
    this.subCategory,
    this.amenities = const [],
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    var list = json['amenities'] as List? ?? [];
    List<Amenity> amenitiesList = list.map((i) => Amenity.fromJson(i)).toList();
    
    return Business(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      about: json['about'],
      subCategory: json['sub_category'],
      amenities: amenitiesList,
    );
  }
}

class Amenity {
  final String id;
  final String name;

  Amenity({required this.id, required this.name});

  factory Amenity.fromJson(Map<String, dynamic> json) {
    return Amenity(id: json['id'], name: json['name']);
  }
}
