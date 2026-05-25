class ProductModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final String condition;
  final String categoryName;
  final int categoryId;
  final String city;
  final String district;
  final double? distance;
  final List<String> imageUrls;
  final String sellerId;
  final String sellerName;
  final String? sellerAvatar;
  final double sellerRating;
  final bool sellerIsVerified;
  final bool isFavourite;
  final int viewCount;
  final String status; // active, sold, paused
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.condition,
    required this.categoryName,
    required this.categoryId,
    required this.city,
    required this.district,
    this.distance,
    required this.imageUrls,
    required this.sellerId,
    required this.sellerName,
    this.sellerAvatar,
    this.sellerRating = 0.0,
    this.sellerIsVerified = false,
    this.isFavourite = false,
    this.viewCount = 0,
    this.status = 'active',
    required this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      condition: json['condition'] ?? 'Kullanılmış',
      categoryName: json['category_name'] ?? '',
      categoryId: json['category_id'] ?? 0,
      city: json['city'] ?? '',
      district: json['district'] ?? '',
      distance: json['distance']?.toDouble(),
      imageUrls: List<String>.from(json['image_urls'] ?? []),
      sellerId: json['seller_id']?.toString() ?? '',
      sellerName: json['seller_name'] ?? '',
      sellerAvatar: json['seller_avatar'],
      sellerRating: (json['seller_rating'] ?? 0.0).toDouble(),
      sellerIsVerified: json['seller_is_verified'] ?? false,
      isFavourite: json['is_favourite'] ?? false,
      viewCount: json['view_count'] ?? 0,
      status: json['status'] ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  String get coverImage =>
      imageUrls.isNotEmpty ? imageUrls.first : '';

  String get formattedPrice {
    if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(price % 1000 == 0 ? 0 : 1)} B ₺';
    }
    return '${price.toStringAsFixed(0)} ₺';
  }

  String get formattedDistance {
    if (distance == null) return '';
    if (distance! < 1) return '${(distance! * 1000).toStringAsFixed(0)} m';
    return '${distance!.toStringAsFixed(1)} km';
  }

  ProductModel copyWith({bool? isFavourite, String? status}) {
    return ProductModel(
      id: id,
      title: title,
      description: description,
      price: price,
      condition: condition,
      categoryName: categoryName,
      categoryId: categoryId,
      city: city,
      district: district,
      distance: distance,
      imageUrls: imageUrls,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerAvatar: sellerAvatar,
      sellerRating: sellerRating,
      sellerIsVerified: sellerIsVerified,
      isFavourite: isFavourite ?? this.isFavourite,
      viewCount: viewCount,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
