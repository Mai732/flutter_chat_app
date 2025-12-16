import 'package:chatapp2/core/utlis/screen_size.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SenderMessageWidget extends StatelessWidget {
  const SenderMessageWidget({
    super.key, 
    required this.message,
    required this.timestamp,
    required this.isRead,
  });
  final String message;
  final DateTime timestamp;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          margin: EdgeInsets.only(
            top: ScreenSize.height / 50,
            bottom: ScreenSize.height / 50,
            right: ScreenSize.width / 20,
          ),
          padding: EdgeInsets.all(ScreenSize.width / 40),
          width: ScreenSize.width / 2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(ScreenSize.width / 20),
              bottomLeft: Radius.circular(ScreenSize.width / 20),
              bottomRight: Radius.circular(ScreenSize.width / 20),
            ),
            color: Theme.of(context).primaryColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontFamily: "Regular",
                ),
              ),
              SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('HH:mm').format(timestamp),
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    isRead ? Icons.done_all : Icons.done,
                    color: isRead ? Colors.blue : Colors.white70,
                    size: 12,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}