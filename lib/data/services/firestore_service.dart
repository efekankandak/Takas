import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';
import '../models/message_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Products ───────────────────────────────────────────────────────────────

  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? query,
    String? sortBy,
    double? minPrice,
    double? maxPrice,
  }) async {
    Query q = _db.collection('products');

    if (categoryId != null && categoryId.isNotEmpty) {
      q = q.where('categoryId', isEqualTo: int.tryParse(categoryId));
    }
    if (minPrice != null) q = q.where('price', isGreaterThanOrEqualTo: minPrice);
    if (maxPrice != null) q = q.where('price', isLessThanOrEqualTo: maxPrice);

    switch (sortBy) {
      case 'price_asc':
        q = q.orderBy('price', descending: false);
        break;
      case 'price_desc':
        q = q.orderBy('price', descending: true);
        break;
      default:
        q = q.orderBy('createdAt', descending: true);
    }

    final snap = await q.limit(50).get();
    var results = snap.docs
        .map((d) => ProductModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();

    // Client-side text search (Firestore'da full-text yok)
    if (query != null && query.isNotEmpty) {
      final q2 = query.toLowerCase();
      results = results
          .where((p) =>
              p.title.toLowerCase().contains(q2) ||
              p.description.toLowerCase().contains(q2) ||
              p.categoryName.toLowerCase().contains(q2))
          .toList();
    }

    return results;
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromJson({'id': doc.id, ...doc.data()!});
  }

  Future<List<ProductModel>> getUserListings(String userId) async {
    final snap = await _db
        .collection('products')
        .where('sellerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => ProductModel.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  Future<String> createProduct({
    required String title,
    required String description,
    required double price,
    required int categoryId,
    required String categoryName,
    required String condition,
    required String city,
    required String district,
    required String sellerId,
    required String sellerName,
    required String sellerAvatar,
    required double sellerRating,
    required bool sellerIsVerified,
    required List<String> imageUrls,
  }) async {
    final ref = await _db.collection('products').add({
      'title': title,
      'description': description,
      'price': price,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'condition': condition,
      'city': city,
      'district': district,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerAvatar': sellerAvatar,
      'sellerRating': sellerRating,
      'sellerIsVerified': sellerIsVerified,
      'imageUrls': imageUrls,
      'viewCount': 0,
      'isFavourite': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> incrementViewCount(String productId) async {
    await _db.collection('products').doc(productId).update({
      'viewCount': FieldValue.increment(1),
    });
  }

  // ─── Favourites ─────────────────────────────────────────────────────────────

  Future<void> addFavourite(String userId, String productId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favourites')
        .doc(productId)
        .set({'addedAt': FieldValue.serverTimestamp()});
  }

  Future<void> removeFavourite(String userId, String productId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favourites')
        .doc(productId)
        .delete();
  }

  Future<Set<String>> getFavouriteIds(String userId) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('favourites')
        .get();
    return snap.docs.map((d) => d.id).toSet();
  }

  Future<List<ProductModel>> getFavouriteProducts(String userId) async {
    final ids = await getFavouriteIds(userId);
    if (ids.isEmpty) return [];

    // Firestore whereIn maks 10 — chunk ile yapıyoruz
    final chunks = <List<String>>[];
    final list = ids.toList();
    for (var i = 0; i < list.length; i += 10) {
      chunks.add(list.sublist(i, i + 10 < list.length ? i + 10 : list.length));
    }

    final products = <ProductModel>[];
    for (final chunk in chunks) {
      final snap = await _db
          .collection('products')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      products.addAll(snap.docs
          .map((d) => ProductModel.fromJson({'id': d.id, ...d.data()})));
    }
    return products;
  }

  // ─── Users ──────────────────────────────────────────────────────────────────

  Future<UserModel?> getUserById(String id) async {
    final doc = await _db.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return UserModel.fromJson({'id': doc.id, ...doc.data()!});
  }

  // ─── Kullanıcı Silme ─────────────────────────────────────────────────────────
  Future<void> deleteUser(String userId) async {
    await _db.collection('users').doc(userId).delete();
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _db.collection('users').doc(userId).update(data);
  }

  // ─── Conversations ──────────────────────────────────────────────────────────

  Stream<List<MessageModel>> watchConversations(String userId) {
    return _db
        .collection('conversations')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => MessageModel.fromJson({'id': d.id, ...d.data()}))
            .toList());
  }

  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    return _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ChatMessage.fromJson({'id': d.id, ...d.data()}))
            .toList());
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
    required String productId,
    required String productTitle,
    required String productImage,
    required List<String> participants,
    required String otherUserName,
    required String otherUserAvatar,
  }) async {
    final batch = _db.batch();

    final convRef = _db.collection('conversations').doc(conversationId);
    final msgRef = convRef.collection('messages').doc();

    batch.set(msgRef, {
      'senderId': senderId,
      'text': text,
      'sentAt': FieldValue.serverTimestamp(),
    });

    batch.set(convRef, {
      'participants': participants,
      'lastMessage': text,
      'lastMessageAt': FieldValue.serverTimestamp(),
      'productId': productId,
      'productTitle': productTitle,
      'productImage': productImage,
      'otherUserName': otherUserName,
      'otherUserAvatar': otherUserAvatar,
      'unreadCount': FieldValue.increment(1),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  // ─── Notifications ────────────────────────────────────────────────────────
  
  Stream<List<NotificationModel>> streamNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => NotificationModel.fromJson(doc.data(), doc.id))
          .toList();
      
      // Client-side sıralama (Index hatası yaşamamak için)
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    final batch = _db.batch();
    final snapshot = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _db.collection('notifications').doc(notificationId).delete();
  }

  Future<void> deleteAllNotifications(String userId) async {
    final batch = _db.batch();
    final snapshot = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  Future<void> createDummyNotification(String userId) async {
    final docRef = _db.collection('notifications').doc();
    final dummy = NotificationModel(
      id: docRef.id,
      userId: userId,
      title: 'Takas Teklifi! #${DateTime.now().second}${DateTime.now().millisecond}',
      message: 'Birisi iPhone 13 ilanınız için takas teklifi gönderdi. Detayları görmek için tıklayın.',
      type: NotificationType.trade,
      isRead: false,
      createdAt: DateTime.now(),
    );
    await docRef.set(dummy.toJson());
  }
}
