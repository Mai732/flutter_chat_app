import 'package:chatapp2/core/utlis/screen_size.dart';
import 'package:chatapp2/features/Auth/data/user_model.dart';
import 'package:chatapp2/features/Home/cubit/chat_cubit.dart';
import 'package:chatapp2/features/Home/data/message_model.dart';
import 'package:chatapp2/features/Home/widgets/reciever_messages.dart';
import 'package:chatapp2/features/Home/widgets/sender_message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});
  static String routeName = 'chat-view';
  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  String _formatMessageDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);
    
    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} h ago';
    } else {
      return DateFormat('MMM dd').format(lastSeen);
    }
  }
 
  bool _shouldShowDateHeader(int index, List<MessageModel> messages) {
    if (index == 0) return true;
    
    final currentDate = DateTime(
      messages[index].dateTime.year,
      messages[index].dateTime.month,
      messages[index].dateTime.day,
    );
    final previousDate = DateTime(
      messages[index - 1].dateTime.year,
      messages[index - 1].dateTime.month,
      messages[index - 1].dateTime.day,
    );
    
    return currentDate != previousDate;
  }

  // Widget for date headers
  Widget _buildDateHeader(String date) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        date,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserModel userModel =
        ModalRoute.of(context)!.settings.arguments as UserModel;

    // Mark messages as read when chat opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BlocProvider.of<ChatCubit>(context).markMessagesAsRead(userModel.email);
    });

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(ScreenSize.height / 50),
            alignment: Alignment.bottomCenter,
            width: ScreenSize.width,
            height: ScreenSize.height / 6,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade400,
                  spreadRadius: 2,
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(ScreenSize.width / 20),
                bottomRight: Radius.circular(ScreenSize.width / 20),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
                ),
                CircleAvatar(
                  radius: ScreenSize.width / 15,
                  backgroundImage: NetworkImage(userModel.image!),
                ),
                const Spacer(flex: 1),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userModel.name,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    // Online status and unread counter
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(userModel.email)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Text(
                            "Offline",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                          );
                        }
                        
                        if (!snapshot.hasData || snapshot.data?.data() == null) {
                          return Text(
                            "Offline",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                          );
                        }
                        
                        final userData = snapshot.data!.data() as Map<String, dynamic>;
                        final isOnline = userData['isOnline'] ?? false;
                        final lastSeen = userData['lastSeen'] != null 
                            ? (userData['lastSeen'] as Timestamp).toDate() 
                            : null;
                        
                        // Get unread count
                        return StreamBuilder<int>(
                          stream: BlocProvider.of<ChatCubit>(context)
                              .getUnreadMessagesCount(userModel.email),
                          builder: (context, unreadSnapshot) {
                            final unreadCount = unreadSnapshot.data ?? 0;
                            
                            if (unreadCount > 0) {
                              return Text(
                                "$unreadCount unread messages",
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.red,
                                ),
                              );
                            } else {
                              if (isOnline == true) {
                                return Text(
                                  "Online",
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.green,
                                  ),
                                );
                              } else {
                                return Text(
                                  lastSeen != null 
                                      ? "Last seen ${_formatLastSeen(lastSeen)}"
                                      : "Offline",
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
                const Spacer(flex: 8),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_vert, color: Colors.black),
                ),
              ],
            ),
          ),
          SizedBox(height: ScreenSize.height / 20),
          StreamBuilder<QuerySnapshot>(
            stream: BlocProvider.of<ChatCubit>(
              context,
            ).getMessagesForSpecificUser(userEmail: userModel.email),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text(snapshot.error.toString()));
              } else if (snapshot.connectionState == ConnectionState.waiting) {
                return Expanded(child: SizedBox());
              } else {
                var messages = snapshot.data!.docs;
                List<MessageModel> messageList = messages.map((doc) {
                  var messageData = doc.data() as Map<String, dynamic>;
                  return MessageModel.fromJson(messageData);
                }).toList();

              
                messageList.sort((a, b) => a.dateTime.compareTo(b.dateTime));

                return Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: messageList.length,
                    itemBuilder: (context, i) {
                      var message = messageList[i];
                      bool isMe =
                          message.senderEmail ==
                          FirebaseAuth.instance.currentUser!.email;
                      
                      return Column(
                        children: [
                          // Date header
                          if (_shouldShowDateHeader(i, messageList))
                            _buildDateHeader(_formatMessageDate(message.dateTime)),
                          
                          // Message widget
                          isMe
                              ? SenderMessageWidget(
                                  message: message.message,
                                  timestamp: message.dateTime,
                                  isRead: message.isRead,
                                )
                              : ReciverMessageWidget(
                                  message: message.message,
                                  timestamp: message.dateTime,
                                ),
                        ],
                      );
                    },
                  ),
                );
              }
            },
          ),

          Container(
            padding: EdgeInsets.all(ScreenSize.height / 50),
            width: ScreenSize.width,
            height: ScreenSize.height / 10,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade400,
                  spreadRadius: 2,
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(ScreenSize.width / 20),
                topRight: Radius.circular(ScreenSize.width / 20),
              ),
            ),
            child: TextField(
              controller: messageController,
              maxLines: 3,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "Type a message",
                hintStyle: Theme.of(context).textTheme.bodySmall,
                suffixIcon: IconButton(
                  onPressed: () async {
                    if (messageController.text.trim().isNotEmpty) {
                      await BlocProvider.of<ChatCubit>(context).sentMessage(
                        message: messageController.text,
                        reciverEmail: userModel.email,
                        createdAt: DateTime.now(),
                      );
                      messageController.clear();
                    }
                  },
                  icon: Icon(Icons.send, color: Theme.of(context).primaryColor),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}