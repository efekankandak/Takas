class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String productId;
  final String productTitle;
  final String? productImage;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
  final String otherUserName;
  final String? otherUserAvatar;
  final bool isOnline;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.productId,
    required this.productTitle,
    this.productImage,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    required this.otherUserName,
    this.otherUserAvatar,
    this.isOnline = false,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    DateTime lastMessageAt;
    final raw = json['lastMessageAt'];
    if (raw == null) {
      lastMessageAt = DateTime.now();
    } else if (raw is DateTime) {
      lastMessageAt = raw;
    } else if (raw.runtimeType.toString().contains('Timestamp')) {
      lastMessageAt = (raw as dynamic).toDate() as DateTime;
    } else {
      lastMessageAt = DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }

    return MessageModel(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      productId: json['productId'] ?? '',
      productTitle: json['productTitle'] ?? '',
      productImage: json['productImage'],
      lastMessage: json['lastMessage'] ?? '',
      lastMessageAt: lastMessageAt,
      unreadCount: json['unreadCount'] ?? 0,
      otherUserName: json['otherUserName'] ?? '',
      otherUserAvatar: json['otherUserAvatar'],
      isOnline: json['isOnline'] ?? false,
    );
  }
}

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    DateTime sentAt;
    final raw = json['sentAt'];
    if (raw == null) {
      sentAt = DateTime.now();
    } else if (raw is DateTime) {
      sentAt = raw;
    } else if (raw.runtimeType.toString().contains('Timestamp')) {
      sentAt = (raw as dynamic).toDate() as DateTime;
    } else {
      sentAt = DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }

    return ChatMessage(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      text: json['text'] ?? '',
      sentAt: sentAt,
      isRead: json['isRead'] ?? false,
    );
  }
}
