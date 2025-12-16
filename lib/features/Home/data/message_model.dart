class MessageModel {
  String message;
  String senderEmail;
  String receiverEmail;
  DateTime dateTime;
  bool isRead;
  String messageId; 

  MessageModel({
    required this.message,
    required this.senderEmail,
    required this.receiverEmail,
    required this.dateTime,
    this.isRead = false, 
    required this.messageId, 
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      message: json['message'],
      senderEmail: json['senderEmail'],
      receiverEmail: json['receiverEmail'],
      dateTime: json['dateTime'].toDate(),
      isRead: json['isRead'] ?? false, // Handle existing messages
      messageId: json['messageId'] ?? '', // Handle existing messages
    );
  }

  Map<String, dynamic> tojson() {
    return {
      'message': message,
      'senderEmail': senderEmail,
      'receiverEmail': receiverEmail,
      'dateTime': dateTime,
      'isRead': isRead, // Add this
      'messageId': messageId, // Add this
    };
  }
}