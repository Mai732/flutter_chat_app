import 'package:chatapp2/core/utlis/screen_size.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReciverMessageWidget extends StatelessWidget {
  const ReciverMessageWidget({
    super.key, 
    required this.message,
    required this.timestamp,
    this.showUnreadCounter = false,
    this.unreadCount = 0,
  });
  
  final String message;
  final DateTime timestamp;
  final bool showUnreadCounter;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              margin: EdgeInsets.only(
                top: ScreenSize.height / 50,
                bottom: ScreenSize.height / 50,
                left: ScreenSize.width / 20,
              ),
              padding: EdgeInsets.all(ScreenSize.width / 40),
              constraints: BoxConstraints(
                maxWidth: ScreenSize.width / 1.8,
                minWidth: ScreenSize.width / 6,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(ScreenSize.width / 20),
                  bottomLeft: Radius.circular(ScreenSize.width / 20),
                  bottomRight: Radius.circular(ScreenSize.width / 20),
                ),
                border: Border.all(color: Theme.of(context).primaryColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('HH:mm').format(timestamp),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 10,
                        ),
                      ),
                      // Unread counter for receiver messages
                      if (showUnreadCounter && unreadCount > 0)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            unreadCount > 9 ? '9+' : unreadCount.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}