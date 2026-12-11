import 'package:flutter/material.dart';

/// Màu chữ "Đang hoạt động" và chấm xanh trên ảnh đại diện
const chatOnlineColor = Color(0xFF22A06B);

/// Chấm xanh góc dưới ảnh đại diện khi người kia đang hoạt động; đặt trong
/// [Stack] cùng ảnh.
class OnlineDot extends StatelessWidget {
  const OnlineDot({super.key, this.size = 12});
  final double size;

  @override
  Widget build(BuildContext context) => Positioned(
    right: 0,
    bottom: 0,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: chatOnlineColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    ),
  );
}
