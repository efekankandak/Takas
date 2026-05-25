import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models/notification_model.dart';
import '../data/services/firestore_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => _notifications;
  
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  
  StreamSubscription<List<NotificationModel>>? _subscription;
  String? _currentUserId;
  late SharedPreferences _prefs;

  // Notification Settings State
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _newMessages = true;
  bool _priceDrops = true;
  bool _orderUpdates = true;

  bool get pushNotifications => _pushNotifications;
  bool get emailNotifications => _emailNotifications;
  bool get newMessages => _newMessages;
  bool get priceDrops => _priceDrops;
  bool get orderUpdates => _orderUpdates;

  NotificationProvider() {
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _pushNotifications = _prefs.getBool('pushNotifications') ?? true;
    _emailNotifications = _prefs.getBool('emailNotifications') ?? false;
    _newMessages = _prefs.getBool('newMessages') ?? true;
    _priceDrops = _prefs.getBool('priceDrops') ?? true;
    _orderUpdates = _prefs.getBool('orderUpdates') ?? true;
    notifyListeners();
  }

  Future<void> updateSettings({
    bool? push,
    bool? email,
    bool? messages,
    bool? prices,
    bool? orders,
  }) async {
    if (push != null) {
      _pushNotifications = push;
      await _prefs.setBool('pushNotifications', push);
    }
    if (email != null) {
      _emailNotifications = email;
      await _prefs.setBool('emailNotifications', email);
    }
    if (messages != null) {
      _newMessages = messages;
      await _prefs.setBool('newMessages', messages);
    }
    if (prices != null) {
      _priceDrops = prices;
      await _prefs.setBool('priceDrops', prices);
    }
    if (orders != null) {
      _orderUpdates = orders;
      await _prefs.setBool('orderUpdates', orders);
    }
    notifyListeners();
  }

  void listenToNotifications(String? userId) {
    if (userId == null) {
      _subscription?.cancel();
      _notifications = [];
      _currentUserId = null;
      notifyListeners();
      return;
    }

    if (_currentUserId == userId) {
      return; // Zaten dinleniyor
    }
    _currentUserId = userId;

    _subscription?.cancel();
    _subscription = _firestoreService.streamNotifications(userId).listen((newNotifications) {
      _notifications = newNotifications;
      notifyListeners();
    }, onError: (e) {
      debugPrint('Bildirimler dinlenirken hata: $e');
    });
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestoreService.markNotificationAsRead(notificationId);
      // State güncellenmesine gerek yok, stream kendisi tetikleyecek
    } catch (e) {
      debugPrint('Bildirim okundu işaretlenemedi: $e');
    }
  }

  Future<void> markAllAsRead() async {
    if (_currentUserId == null) return;
    try {
      await _firestoreService.markAllNotificationsAsRead(_currentUserId!);
    } catch (e) {
      debugPrint('Tümü okundu işaretlenemedi: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestoreService.deleteNotification(notificationId);
    } catch (e) {
      debugPrint('Bildirim silinemedi: $e');
      rethrow;
    }
  }

  Future<void> deleteAll() async {
    if (_currentUserId == null) return;
    try {
      await _firestoreService.deleteAllNotifications(_currentUserId!);
    } catch (e) {
      debugPrint('Tümü silinemedi: $e');
      rethrow;
    }
  }

  Future<void> createDummy() async {
    if (_currentUserId == null) throw Exception('Kullanıcı girişi yapılmamış.');
    
    // Check if new message/trade notifications are allowed in settings
    if (!_pushNotifications || !_newMessages) {
      debugPrint('Bildirim ayarları kapalı, test bildirimi engellendi.');
      throw Exception('Ayarlarınızdan Yeni Mesaj bildirimleri kapalı!');
    }
    
    try {
      await _firestoreService.createDummyNotification(_currentUserId!);
    } catch (e) {
      debugPrint('Test bildirimi oluşturulamadı: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
