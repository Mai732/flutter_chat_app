import 'package:chatapp2/features/Auth/data/user_model.dart';

class ChatModel {
  final UserModel user;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatModel({
    required this.user,
    required this.lastMessage,
    required this.lastMessageTime,
      required this.unreadCount
  });
}
