import 'package:flutter/material.dart';

/// Bong bóng tin nhắn: [outgoing] = câu người dùng gửi (xanh, bên phải),
/// ngược lại là lời trợ lý (xám, bên trái)
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.child, this.outgoing = false});
  final Widget child;
  final bool outgoing;

  @override
  Widget build(BuildContext context) => Align(
    alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: EdgeInsets.only(bottom: 16, left: outgoing ? 32 : 0),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: outgoing ? const Color(0xFF007AFF) : const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          fontSize: 16,
          height: 1.42,
          color: outgoing ? Colors.white : const Color(0xFF202020),
        ),
        child: child,
      ),
    ),
  );
}
