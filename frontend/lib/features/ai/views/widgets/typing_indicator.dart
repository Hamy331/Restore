import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bong bóng ba chấm nhấp nhô như khi bên kia đang gõ, kèm dòng nhỏ [label]
/// cho bước trợ lý đang làm (nếu có)
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, required this.semanticsLabel, this.label});

  /// Đọc cho trình đọc màn hình khi không có [label]
  final String semanticsLabel;
  final String? label;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Chấm thứ [i] nảy lên lần lượt, mỗi chấm trễ hơn chấm trước một nhịp
  double _lift(int i) {
    final t = (_controller.value - i * 0.15) % 1.0;
    return t < 0.4 ? math.sin(t / 0.4 * math.pi) : 0;
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    return Semantics(
      label: label ?? widget.semanticsLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F4),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
                            child: Transform.translate(
                              offset: Offset(0, -3 * _lift(i)),
                              child: Opacity(
                                opacity: 0.35 + 0.65 * _lift(i),
                                child: const DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Color(0xFF8E8E93),
                                    shape: BoxShape.circle,
                                  ),
                                  child: SizedBox(width: 7, height: 7),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: label == null
                      ? const SizedBox.shrink()
                      : Padding(
                          key: ValueKey(label),
                          padding: const EdgeInsets.only(top: 6, left: 8),
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
