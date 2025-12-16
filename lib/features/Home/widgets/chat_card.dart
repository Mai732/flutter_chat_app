import 'package:chatapp2/core/utlis/screen_size.dart';
import 'package:chatapp2/data/chat_view_model.dart';
import 'package:flutter/material.dart';

class ChatCardWidget extends StatelessWidget {
  const ChatCardWidget({
    super.key,
    required this.chatViewModel,
    required this.onTap,
  });
  final ChatViewModel chatViewModel;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: EdgeInsets.only(
        top: ScreenSize.height / 40,
        bottom: ScreenSize.height / 50,
      ),
      width: ScreenSize.width,
      height: ScreenSize.height / 11,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).primaryColor, width: 3),
        borderRadius: BorderRadius.circular(ScreenSize.width / 40),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Stack(
          children: [
            CircleAvatar(
              radius: ScreenSize.width / 15,
              backgroundImage: NetworkImage(chatViewModel.avatarUrl),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                radius: ScreenSize.width / 40,
                backgroundColor: chatViewModel.isOnline ? Colors.green : Colors.grey, 
              ),
            ),
          ],
        ),
        title: Text(
          chatViewModel.name,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: Text(
          chatViewModel.message,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              chatViewModel.time,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 4),
            if (chatViewModel.unReadMessageCount > 0)
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  chatViewModel.unReadMessageCount > 99 
                    ? '99+' 
                    : chatViewModel.unReadMessageCount.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}