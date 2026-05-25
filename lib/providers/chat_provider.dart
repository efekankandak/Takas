import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models/message_model.dart';
import '../data/services/firestore_service.dart';

class ChatProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  String? _currentUserId;
  StreamSubscription? _conversationsSub;
  StreamSubscription? _messagesSub;

  List<MessageModel> _conversations = [];
  List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<MessageModel> get conversations => _conversations;
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  int get totalUnread =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  void setCurrentUser(String? userId) {
    _currentUserId = userId;
    if (userId != null) {
      _listenToConversations();
    } else {
      _conversationsSub?.cancel();
      _conversations = [];
      notifyListeners();
    }
  }

  void _listenToConversations() {
    _conversationsSub?.cancel();
    if (_currentUserId == null) return;

    _isLoading = true;
    notifyListeners();

    _conversationsSub = _service.watchConversations(_currentUserId!).listen(
      (data) {
        _conversations = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void loadMessages(String conversationId) {
    _messagesSub?.cancel();
    _messages = [];
    _isLoading = true;
    notifyListeners();

    _messagesSub = _service.watchMessages(conversationId).listen(
      (data) {
        _messages = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
    required String productId,
    required String productTitle,
    required String productImage,
    required List<String> participants,
    required String otherUserName,
    required String otherUserAvatar,
  }) async {
    if (_currentUserId == null) return;

    // Stream dinlediği için mesaj hemen eklenecek
    await _service.sendMessage(
      conversationId: conversationId,
      senderId: _currentUserId!,
      text: text,
      productId: productId,
      productTitle: productTitle,
      productImage: productImage,
      participants: participants,
      otherUserName: otherUserName,
      otherUserAvatar: otherUserAvatar,
    );
  }

  @override
  void dispose() {
    _conversationsSub?.cancel();
    _messagesSub?.cancel();
    super.dispose();
  }
}
