import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:chatapp2/features/Auth/data/user_model.dart';
import 'package:chatapp2/features/Home/data/chat_model.dart';
import 'package:chatapp2/features/Home/data/message_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:meta/meta.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit() : super(ChatInitial());
  
  final DatabaseReference _presenceRef = FirebaseDatabase.instance.ref().child('presence');
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
  
  void setUserOnline() {
    _presenceRef.child(currentUserId).set({
      'isOnline': true,
      'lastSeen': ServerValue.timestamp,
    });
    
    _presenceRef.child(currentUserId).onDisconnect().set({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  void setUserOffline() {
    _presenceRef.child(currentUserId).set({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  Stream<bool> getUserOnlineStatus(String userId) {
    return _presenceRef.child(userId).onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        return data['isOnline'] ?? false;
      }
      return false;
    });
  }

  Future<bool> getUserOnlineStatusOnce(String userId) async {
    final snapshot = await _presenceRef.child(userId).once();
    final data = snapshot.snapshot.value as Map?;
    if (data != null) {
      return data['isOnline'] ?? false;
    }
    return false;
  }

  sentMessage({
    required String message,
    required String reciverEmail,
    required DateTime createdAt,
  }) async {
    final messageId = FirebaseFirestore.instance.collection('Messages').doc().id;
    
    MessageModel messageModel = MessageModel(
      senderEmail: FirebaseAuth.instance.currentUser!.email.toString(),
      receiverEmail: reciverEmail,
      message: message,
      dateTime: createdAt,
      isRead: false,
      messageId: messageId, 
    );
    
    await FirebaseFirestore.instance
        .collection('Messages')
        .doc(messageId) 
        .set(messageModel.tojson());
  }

  Stream<QuerySnapshot> getMessagesForSpecificUser({
    required String userEmail,
  }) async* {
    try {
      yield* FirebaseFirestore.instance
          .collection('Messages')
          .where(
            Filter.or(
              Filter.and(
                Filter(
                  "senderEmail",
                  isEqualTo: FirebaseAuth.instance.currentUser!.email,
                ),
                Filter("receiverEmail", isEqualTo: userEmail),
              ),
              Filter.and(
                Filter("senderEmail", isEqualTo: userEmail),
                Filter(
                  "receiverEmail",
                  isEqualTo: FirebaseAuth.instance.currentUser!.email,
                ),
              ),
            ),
          )
          .snapshots();
    } catch (e) {
      log(e.toString());
      throw Exception(e.toString());
    }
  }

  getpartnerData({required String email}) async {
    var user = await FirebaseFirestore.instance
        .collection('users')
        .doc(email)
        .get();
    UserModel userModel = UserModel.fromJson(user.data()!);
    return userModel;
  }

  Stream<List<ChatModel>> getlastTimeMessages() async* {
    final currentEmail = FirebaseAuth.instance.currentUser!.email;
    CollectionReference Messages = FirebaseFirestore.instance.collection(
      'Messages',
    );
    
    await for (var snapshot in Messages.snapshots()) {
      List<MessageModel> myMessages = snapshot.docs
          .map((e) => MessageModel.fromJson(e.data() as Map<String, dynamic>))
          .where(
            (msg) =>
                msg.senderEmail == currentEmail ||
                msg.receiverEmail == currentEmail,
          )
          .toList();
      
      Map<String, MessageModel> lastMessages = {};
      for (var msg in myMessages) {
        String charpartner = msg.senderEmail == currentEmail
            ? msg.receiverEmail
            : msg.senderEmail;
        if (!lastMessages.containsKey(charpartner) ||
            msg.dateTime.isAfter(lastMessages[charpartner]!.dateTime)) {
          lastMessages[charpartner] = msg;
        }
      }
      
      List<ChatModel> chatList = [];
      for (var entry in lastMessages.entries) {
        UserModel userModel = await getpartnerData(email: entry.key);
        
        var userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(entry.key)
            .get();
        
        String? userFirebaseId;
        if (userDoc.exists && userDoc.data() != null) {
          userFirebaseId = userDoc.data()!['uid'];
        }
        
        bool isOnline = false;
        if (userFirebaseId != null && userFirebaseId.isNotEmpty) {
          isOnline = await getUserOnlineStatusOnce(userFirebaseId);
        }

        // Calculate unread messages count for this chat partner
        final unreadMessagesQuery = await FirebaseFirestore.instance
            .collection('Messages')
            .where('receiverEmail', isEqualTo: currentEmail)
            .where('senderEmail', isEqualTo: entry.key)
            .where('isRead', isEqualTo: false)
            .get();
        
        final unreadCount = unreadMessagesQuery.docs.length;
        
        chatList.add(
          ChatModel(
            user: userModel.copyWith(isOnline: isOnline),
            lastMessage: entry.value.message,
            lastMessageTime: entry.value.dateTime,
            unreadCount: unreadCount, 
          ),
        );
      }
      
      chatList.sort((x, y) => y.lastMessageTime.compareTo(x.lastMessageTime));
      yield chatList;
    }
  }

  // Add method to mark messages as read
  markMessagesAsRead(String senderEmail) async {
    try {
      final currentUserEmail = FirebaseAuth.instance.currentUser!.email!;
      
      final querySnapshot = await FirebaseFirestore.instance
          .collection('Messages')
          .where('receiverEmail', isEqualTo: currentUserEmail)
          .where('senderEmail', isEqualTo: senderEmail)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      
      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      
      await batch.commit();
    } catch (e) {
      log(e.toString());
    }
  }

  Stream<int> getUnreadMessagesCount(String senderEmail) {
    final currentUserEmail = FirebaseAuth.instance.currentUser!.email!;
    
    return FirebaseFirestore.instance
        .collection('Messages')
        .where('receiverEmail', isEqualTo: currentUserEmail)
        .where('senderEmail', isEqualTo: senderEmail)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

 
  Stream<int> getTotalUnreadMessagesCount() {
    final currentUserEmail = FirebaseAuth.instance.currentUser!.email!;
    
    return FirebaseFirestore.instance
        .collection('Messages')
        .where('receiverEmail', isEqualTo: currentUserEmail)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}