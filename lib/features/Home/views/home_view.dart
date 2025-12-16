import 'package:chatapp2/core/cubit/theme_cubit.dart';
import 'package:chatapp2/core/database/cache_helper.dart';
import 'package:chatapp2/core/utlis/screen_size.dart';
import 'package:chatapp2/data/chat_view_model.dart';
import 'package:chatapp2/features/Auth/views/login_view.dart';
import 'package:chatapp2/features/Home/cubit/chat_cubit.dart';
import 'package:chatapp2/features/Home/data/chat_model.dart';
import 'package:chatapp2/features/Home/views/chat_view.dart';
import 'package:chatapp2/features/Home/widgets/chat_card.dart';
import 'package:chatapp2/features/get%20All%20Users/views/get_all_users_view.dart';
import 'package:chatapp2/features/profile/cubit/profile_cubit.dart';
import 'package:chatapp2/features/profile/views/profile_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  static String routeName = 'home-view';
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().getuser();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = context.select((ThemeCubit cubit) => cubit.state == ThemeMode.dark);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text("Chats", style: Theme.of(context).textTheme.headlineLarge),
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, ProfileView.routeName);
            },
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                String? imageUrl;
                
                if (state is GetProfileSuccess) {
                  imageUrl = state.userModel.image;
                } else {
                  imageUrl = CacheHelper.getData(key: 'image');
                }
                
                return CircleAvatar(
                  radius: ScreenSize.width / 15,
                  backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                      ? NetworkImage(imageUrl)
                      : AssetImage('assets/default_avatar.png') as ImageProvider,
                );
              },
            ),
          ),
        ),
        actions: [
          Switch(
            value: isDark, 
            onChanged: (value) {
              context.read<ThemeCubit>().togglingTheme();
            },
          ),
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, LoginView.routeName);
            },
            icon: Icon(Icons.logout, color: Theme.of(context).primaryColor),
          ),
        ],
      ),
      floatingActionButton: IconButton(
        onPressed: () {
          Navigator.pushNamed(context, GetAllUsersView.routeName);
        },
        style: IconButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
        ),
        icon: Icon(
          Icons.chat,
          color: Colors.white,
          size: ScreenSize.height / 25,
        ),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: EdgeInsets.only(
          left: ScreenSize.width / 30,
          right: ScreenSize.width / 30,
        ),
        child: Column(
          children: [
            // Unread messages summary (optional)
            StreamBuilder<List<ChatModel>>(
              stream: BlocProvider.of<ChatCubit>(context).getlastTimeMessages(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final totalUnread = snapshot.data!
                      .fold(0, (sum, chat) => sum + (chat.unreadCount ?? 0));
                  
                  if (totalUnread > 0) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mark_chat_unread, size: 16, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            '$totalUnread unread message${totalUnread > 1 ? 's' : ''}',
                            style: TextStyle(
                              color: Colors.blue.shade800,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                }
                return SizedBox();
              },
            ),
            
            Expanded(
              child: StreamBuilder<List<ChatModel>>(
                stream: BlocProvider.of<ChatCubit>(context).getlastTimeMessages(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (snapshot.hasData) {
                    List<ChatModel> chatList = snapshot.data!;
                    
                    if (chatList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat, size: 64, color: Colors.grey.shade400),
                            SizedBox(height: 16),
                            Text(
                              'No chats yet',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              'Start a conversation by tapping the chat button',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    return ListView.builder(
                      itemCount: chatList.length,
                      itemBuilder: (context, index) {
                        final chat = chatList[index];
                        final unreadCount = chat.unreadCount;
                        
                        return ChatCardWidget(
                          chatViewModel: ChatViewModel(
                            name: chat.user.name,
                            message: chat.lastMessage,
                            time: DateFormat.jm().format(chat.lastMessageTime),
                            avatarUrl: chat.user.image!,
                            unReadMessageCount: unreadCount,
                            isOnline: chat.user.isOnline ?? false,
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              ChatView.routeName,
                              arguments: chat.user,
                            );
                          },
                        );
                      },
                    );
                  }
                  return Container();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}