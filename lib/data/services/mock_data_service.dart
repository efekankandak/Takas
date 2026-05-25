import 'dart:async';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';

class MockDataService {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;
  MockDataService._internal();

  // ─── Mock Users ────────────────────────────────────────────────────────────

  static final List<UserModel> _users = [
    UserModel(
      id: 'u1',
      name: 'Ahmet Yılmaz',
      email: 'ahmet@example.com',
      phone: '0532 111 22 33',
      avatarUrl: 'https://randomuser.me/api/portraits/men/32.jpg',
      city: 'İstanbul',
      rating: 4.8,
      totalListings: 12,
      createdAt: DateTime(2023, 3, 15),
    ),
    UserModel(
      id: 'u2',
      name: 'Ayşe Kaya',
      email: 'ayse@example.com',
      phone: '0541 222 33 44',
      avatarUrl: 'https://randomuser.me/api/portraits/women/44.jpg',
      city: 'Ankara',
      rating: 4.6,
      totalListings: 8,
      createdAt: DateTime(2023, 6, 20),
    ),
    UserModel(
      id: 'u3',
      name: 'Mehmet Demir',
      email: 'mehmet@example.com',
      phone: '0555 333 44 55',
      avatarUrl: 'https://randomuser.me/api/portraits/men/67.jpg',
      city: 'İzmir',
      rating: 4.9,
      totalListings: 25,
      createdAt: DateTime(2022, 11, 5),
    ),
    UserModel(
      id: 'u4',
      name: 'Zeynep Arslan',
      email: 'zeynep@example.com',
      avatarUrl: 'https://randomuser.me/api/portraits/women/21.jpg',
      city: 'Bursa',
      rating: 4.3,
      totalListings: 5,
      createdAt: DateTime(2024, 1, 10),
    ),
  ];

  // ─── Mock Products ──────────────────────────────────────────────────────────

  static final List<ProductModel> _products = [
    ProductModel(
      id: 'p1',
      title: 'iPhone 14 Pro Max 256GB',
      description:
          'Mükemmel durumda, kutusunda, tüm aksesuarlarıyla birlikte. Ekranında çizik yok, kasası tertemiz. Fatura ve garanti belgesi mevcuttur.',
      price: 28500,
      condition: 'Az Kullanılmış',
      categoryName: 'Elektronik',
      categoryId: 1,
      city: 'İstanbul',
      district: 'Kadıköy',
      distance: 0.8,
      imageUrls: [
        'https://images.unsplash.com/photo-1710020734541-ac8e98afb3b7?w=600',
        'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=600',
        'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=600',
      ],
      sellerId: 'u1',
      sellerName: 'Ahmet Yılmaz',
      sellerAvatar: 'https://randomuser.me/api/portraits/men/32.jpg',
      sellerRating: 4.8,
      viewCount: 342,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ProductModel(
      id: 'p2',
      title: 'Bisiklet - Giant Escape 3',
      description:
          'Giant Escape 3 şehir bisikleti, 2022 model. Sadece 500 km kullanıldı. Jant, fren ve vites sistemi mükemmel çalışıyor.',
      price: 8750,
      condition: 'İyi',
      categoryName: 'Spor',
      categoryId: 6,
      city: 'İstanbul',
      district: 'Beşiktaş',
      distance: 2.1,
      imageUrls: [
        'https://images.unsplash.com/photo-1532298229144-0ec0c57515c7?w=600',
        'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=600',
      ],
      sellerId: 'u2',
      sellerName: 'Ayşe Kaya',
      sellerAvatar: 'https://randomuser.me/api/portraits/women/44.jpg',
      sellerRating: 4.6,
      viewCount: 128,
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    ProductModel(
      id: 'p3',
      title: 'MacBook Pro 14" M2 Pro',
      description:
          '16GB RAM, 512GB SSD. AppleCare ile güvence altında. Profesyonel kullanım için ideal. Temiz kullanım, herhangi bir hasar yok.',
      price: 52000,
      condition: 'Az Kullanılmış',
      categoryName: 'Elektronik',
      categoryId: 1,
      city: 'Ankara',
      district: 'Çankaya',
      distance: 3.5,
      imageUrls: [
        'https://images.unsplash.com/photo-1611186871525-ac3e1d30e84d?w=600',
        'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600',
      ],
      sellerId: 'u3',
      sellerName: 'Mehmet Demir',
      sellerAvatar: 'https://randomuser.me/api/portraits/men/67.jpg',
      sellerRating: 4.9,
      viewCount: 567,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ProductModel(
      id: 'p4',
      title: 'Sony PlayStation 5',
      description:
          'PS5 Disk versiyonu. Garanti süresi devam ediyor. 2 DualSense controller, 3 oyun dahil. Kutusunda, sıfır gibi.',
      price: 14900,
      condition: 'İyi',
      categoryName: 'Oyun',
      categoryId: 8,
      city: 'İzmir',
      district: 'Konak',
      distance: 5.0,
      imageUrls: [
        'https://images.unsplash.com/photo-1607853202273-797f1c22a38e?w=600',
        'https://images.unsplash.com/photo-1622297845775-5ff3fef71d13?w=600',
      ],
      sellerId: 'u1',
      sellerName: 'Ahmet Yılmaz',
      sellerAvatar: 'https://randomuser.me/api/portraits/men/32.jpg',
      sellerRating: 4.8,
      viewCount: 891,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ProductModel(
      id: 'p5',
      title: 'Nike Air Max 270 - 43 Numara',
      description:
          'Az kullanılmış, 43 numara. Orijinal kutusunda. Herhangi bir renk solması yok. Temiz tutulmuştur.',
      price: 2800,
      condition: 'Az Kullanılmış',
      categoryName: 'Giyim',
      categoryId: 2,
      city: 'İstanbul',
      district: 'Şişli',
      distance: 1.3,
      imageUrls: [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
        'https://images.unsplash.com/photo-1600269452121-4f2416e55c28?w=600',
      ],
      sellerId: 'u4',
      sellerName: 'Zeynep Arslan',
      sellerAvatar: 'https://randomuser.me/api/portraits/women/21.jpg',
      sellerRating: 4.3,
      viewCount: 201,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ProductModel(
      id: 'p6',
      title: 'IKEA Malm Çekmeceli Yatak',
      description:
          'IKEA Malm çekmeceli kral yatak. 160x200 cm. Demonte, tüm vidaları ve kılavuzu mevcut. Çok az kullanıldı.',
      price: 3200,
      condition: 'İyi',
      categoryName: 'Mobilya',
      categoryId: 3,
      city: 'Bursa',
      district: 'Nilüfer',
      distance: 8.7,
      imageUrls: [
        'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600',
        'https://images.unsplash.com/photo-1540518614846-7eded433c457?w=600',
      ],
      sellerId: 'u2',
      sellerName: 'Ayşe Kaya',
      sellerAvatar: 'https://randomuser.me/api/portraits/women/44.jpg',
      sellerRating: 4.6,
      viewCount: 89,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    ProductModel(
      id: 'p7',
      title: 'Dune - Frank Herbert (Türkçe)',
      description:
          'Dune serisi 6 kitabın tamamı. Çok az okundu, temiz. Türkçe baskı. Satışta birlikte veya ayrı satılabilir.',
      price: 450,
      condition: 'İyi',
      categoryName: 'Kitap',
      categoryId: 5,
      city: 'İstanbul',
      district: 'Kadıköy',
      distance: 0.5,
      imageUrls: [
        'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=600',
        'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=600',
      ],
      sellerId: 'u3',
      sellerName: 'Mehmet Demir',
      sellerAvatar: 'https://randomuser.me/api/portraits/men/67.jpg',
      sellerRating: 4.9,
      viewCount: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    ProductModel(
      id: 'p8',
      title: 'Fender Stratocaster Elektro Gitar',
      description:
          'Fender Player Series Stratocaster, Sunburst renk. Küçük bir göbek çizigi dışında mükemmel durumda. Kılıf ve kablo dahil.',
      price: 22000,
      condition: 'İyi',
      categoryName: 'Müzik',
      categoryId: 9,
      city: 'İzmir',
      district: 'Alsancak',
      distance: 12.3,
      imageUrls: [
        'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=600',
        'https://images.unsplash.com/photo-1516924962500-2b4b3b99ea02?w=600',
      ],
      sellerId: 'u1',
      sellerName: 'Ahmet Yılmaz',
      sellerAvatar: 'https://randomuser.me/api/portraits/men/32.jpg',
      sellerRating: 4.8,
      viewCount: 156,
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
    ProductModel(
      id: 'p9',
      title: 'Samsung 65" 4K QLED TV',
      description:
          'Samsung QE65Q80C 4K QLED TV, 2023 model. Sorunsuz çalışıyor. Orijinal kumaş uzaktan kumandası var.',
      price: 18500,
      condition: 'Az Kullanılmış',
      categoryName: 'Elektronik',
      categoryId: 1,
      city: 'Ankara',
      district: 'Keçiören',
      distance: 6.2,
      imageUrls: [
        'https://images.unsplash.com/photo-1593359677879-a4bb92f829e1?w=600',
        'https://images.unsplash.com/photo-1461151304267-38566b6dae96?w=600',
      ],
      sellerId: 'u4',
      sellerName: 'Zeynep Arslan',
      sellerAvatar: 'https://randomuser.me/api/portraits/women/21.jpg',
      sellerRating: 4.3,
      viewCount: 423,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    ProductModel(
      id: 'p10',
      title: 'Dyson V15 Detect Kablosuz Süpürge',
      description:
          'Dyson V15 Detect, 2023 alım. Garanti var. Tüm aparatları mevcut. Evcil hayvan yok, temiz kullanım.',
      price: 9800,
      condition: 'İyi',
      categoryName: 'Ev & Yaşam',
      categoryId: 7,
      city: 'İstanbul',
      district: 'Ataşehir',
      distance: 4.1,
      imageUrls: [
        'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600',
      ],
      sellerId: 'u2',
      sellerName: 'Ayşe Kaya',
      sellerAvatar: 'https://randomuser.me/api/portraits/women/44.jpg',
      sellerRating: 4.6,
      viewCount: 267,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ProductModel(
      id: 'p11',
      title: 'Yoga Matı + Pilates Ekipmanları',
      description:
          'Lululemon Yoga matı (6mm), 2 pilates topu, 3 direnç bandı seti. Tamamı az kullanılmış durumda.',
      price: 850,
      condition: 'Az Kullanılmış',
      categoryName: 'Spor',
      categoryId: 6,
      city: 'İstanbul',
      district: 'Bakırköy',
      distance: 3.8,
      imageUrls: [
        'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=600',
      ],
      sellerId: 'u3',
      sellerName: 'Mehmet Demir',
      sellerAvatar: 'https://randomuser.me/api/portraits/men/67.jpg',
      sellerRating: 4.9,
      viewCount: 78,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ProductModel(
      id: 'p12',
      title: 'Nintendo Switch OLED + 10 Oyun',
      description:
          'Nintendo Switch OLED, 64GB. 10 oyun kartriç dahil: Zelda, Mario, Metroid ve daha fazlası. Kutusu ve şarj standı mevcut.',
      price: 12500,
      condition: 'İyi',
      categoryName: 'Oyun',
      categoryId: 8,
      city: 'Bursa',
      district: 'Osmangazi',
      distance: 9.5,
      imageUrls: [
        'https://images.unsplash.com/photo-1578303512597-81e6cc155b3e?w=600',
        'https://images.unsplash.com/photo-1585620385456-4759f9b5c7d9?w=600',
      ],
      sellerId: 'u4',
      sellerName: 'Zeynep Arslan',
      sellerAvatar: 'https://randomuser.me/api/portraits/women/21.jpg',
      sellerRating: 4.3,
      viewCount: 534,
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
  ];

  // ─── Mock Conversations ─────────────────────────────────────────────────────

  static final List<MessageModel> _conversations = [
    MessageModel(
      id: 'c1',
      senderId: 'me',
      receiverId: 'u1',
      productId: 'p3',
      productTitle: 'MacBook Pro 14"',
      productImage: 'https://images.unsplash.com/photo-1611186871525-ac3e1d30e84d?w=200',
      lastMessage: 'Ürün hala satılık mı?',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
      otherUserName: 'Ahmet Yılmaz',
      otherUserAvatar: 'https://randomuser.me/api/portraits/men/32.jpg',
      isOnline: true,
    ),
    MessageModel(
      id: 'c2',
      senderId: 'me',
      receiverId: 'u2',
      productId: 'p2',
      productTitle: 'Giant Escape 3',
      productImage: 'https://images.unsplash.com/photo-1532298229144-0ec0c57515c7?w=200',
      lastMessage: 'Fiyatta indirim var mı?',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 0,
      otherUserName: 'Ayşe Kaya',
      otherUserAvatar: 'https://randomuser.me/api/portraits/women/44.jpg',
      isOnline: false,
    ),
    MessageModel(
      id: 'c3',
      senderId: 'me',
      receiverId: 'u3',
      productId: 'p8',
      productTitle: 'Fender Stratocaster',
      productImage: 'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=200',
      lastMessage: 'Yarın görüşebiliriz.',
      lastMessageAt: DateTime.now().subtract(const Duration(days: 1)),
      unreadCount: 1,
      otherUserName: 'Mehmet Demir',
      otherUserAvatar: 'https://randomuser.me/api/portraits/men/67.jpg',
      isOnline: false,
    ),
  ];

  // ─── API-like Methods ───────────────────────────────────────────────────────

  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? query,
    String? sortBy,
    double? minPrice,
    double? maxPrice,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    List<ProductModel> results = List.from(_products);

    if (categoryId != null && categoryId.isNotEmpty) {
      results = results
          .where((p) => p.categoryId.toString() == categoryId)
          .toList();
    }

    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      results = results
          .where((p) =>
              p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.categoryName.toLowerCase().contains(q))
          .toList();
    }

    if (minPrice != null) {
      results = results.where((p) => p.price >= minPrice).toList();
    }
    if (maxPrice != null) {
      results = results.where((p) => p.price <= maxPrice).toList();
    }

    switch (sortBy) {
      case 'price_asc':
        results.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        results.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'newest':
        results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'nearest':
        results.sort((a, b) => (a.distance ?? 99).compareTo(b.distance ?? 99));
        break;
      default:
        results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return results;
  }

  Future<ProductModel?> getProductById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<ProductModel>> getUserListings(String userId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _products.where((p) => p.sellerId == userId).toList();
  }

  Future<UserModel?> getUserById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<MessageModel>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _conversations;
  }

  Future<List<ChatMessage>> getChatMessages(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      ChatMessage(
        id: 'm1',
        senderId: 'me',
        text: 'Merhaba! Ürün hala satılık mı?',
        sentAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
      ChatMessage(
        id: 'm2',
        senderId: 'u1',
        text: 'Evet, hala satılık. İlgilendiğiniz için teşekkürler.',
        sentAt: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      ChatMessage(
        id: 'm3',
        senderId: 'me',
        text: 'Fiyatta bir indirim yapabilir misiniz?',
        sentAt: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
      ChatMessage(
        id: 'm4',
        senderId: 'u1',
        text: 'Küçük bir indirim yapabilirim, ne kadar düşünüyordunuz?',
        sentAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      ChatMessage(
        id: 'm5',
        senderId: 'me',
        text: 'Ürün hala satılık mı?',
        sentAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ];
  }

  Future<bool> toggleFavourite(String productId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index] = _products[index].copyWith(
        isFavourite: !_products[index].isFavourite,
      );
      return _products[index].isFavourite;
    }
    return false;
  }

  Future<List<ProductModel>> getFavourites() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _products.where((p) => p.isFavourite).toList();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'success': true,
      'token': 'mock_jwt_token_12345',
      'user': _users.first.toJson(),
    };
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'success': true,
      'token': 'mock_jwt_token_new_user',
      'user': UserModel(
        id: 'new_user_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        city: 'İstanbul',
        createdAt: DateTime.now(),
      ).toJson(),
    };
  }

  Future<bool> createProduct({
    required String title,
    required String description,
    required double price,
    required int categoryId,
    required String condition,
    required List<String> imagePaths,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
