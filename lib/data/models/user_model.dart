class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? city;
  final double rating;
  final int totalListings;
  final DateTime createdAt;
  final bool isVerified;
  final bool isPhoneVerified;
  final bool isEmailVerified;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.city,
    this.rating = 0.0,
    this.totalListings = 0,
    required this.createdAt,
    this.isVerified = false,
    this.isPhoneVerified = false,
    this.isEmailVerified = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Firestore Timestamp veya ISO string
    DateTime createdAt;
    final rawDate = json['createdAt'] ?? json['created_at'];
    if (rawDate == null) {
      createdAt = DateTime.now();
    } else if (rawDate is DateTime) {
      createdAt = rawDate;
    } else if (rawDate.runtimeType.toString().contains('Timestamp')) {
      createdAt = (rawDate as dynamic).toDate() as DateTime;
    } else {
      createdAt = DateTime.tryParse(rawDate.toString()) ?? DateTime.now();
    }

    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      city: json['city'],
      rating: (json['rating'] ?? 0.0).toDouble(),
      totalListings: json['totalListings'] ?? json['total_listings'] ?? 0,
      createdAt: createdAt,
      isVerified: json['isVerified'] ?? true, // Demo amaçlı varsayılan olarak true yapıldı
      isPhoneVerified: json['isPhoneVerified'] ?? false,
      isEmailVerified: json['isEmailVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'city': city,
      'rating': rating,
      'totalListings': totalListings,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
      'isPhoneVerified': isPhoneVerified,
      'isEmailVerified': isEmailVerified,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? city,
    double? rating,
    int? totalListings,
    DateTime? createdAt,
    bool? isPhoneVerified,
    bool? isEmailVerified,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      city: city ?? this.city,
      rating: rating ?? this.rating,
      totalListings: totalListings ?? this.totalListings,
      createdAt: createdAt ?? this.createdAt,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
