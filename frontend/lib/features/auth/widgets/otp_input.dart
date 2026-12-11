import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';

/// Ô nhập mã OTP 6 số.
///
/// Chỉ có MỘT ô nhập thật (trong suốt, phủ lên trên), 6 ô bên dưới chỉ để
/// hiển thị từng số. Gõ nhanh, xóa lùi, dán cả mã hay bàn phím tự điền mã từ
/// SMS đều đi qua cùng một ô nên số không bị nhảy sang ô khác.
class OtpInput extends StatefulWidget {
  const OtpInput({this.onChanged, this.length = 6, super.key});
  final ValueChanged<String>? onChanged;
  final int length;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_refresh);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_refresh);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _onChanged(String value) {
    // Con trỏ luôn ở cuối: không chèn số vào giữa mã
    if (_controller.selection.baseOffset != value.length) {
      _controller.selection = TextSelection.collapsed(offset: value.length);
    }
    setState(() {});
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final active = _focusNode.hasFocus
        ? code.length.clamp(0, widget.length - 1)
        : -1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = ((constraints.maxWidth - 50) / widget.length).clamp(
          40.0,
          48.0,
        );
        return SizedBox(
          height: 52,
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(widget.length, (index) {
                  final focused = index == active;
                  return Container(
                    key: ValueKey('otp-box-$index'),
                    width: boxWidth,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: focused ? AppColors.primary : AppColors.border,
                        width: focused ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      index < code.length ? code[index] : '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }),
              ),
              // Ô nhập thật: trong suốt, phủ cả hàng để chạm vào đâu cũng mở bàn phím
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    key: const ValueKey('otp-field'),
                    controller: _controller,
                    focusNode: _focusNode,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    keyboardType: TextInputType.number,
                    maxLength: widget.length,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    autocorrect: false,
                    enableSuggestions: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: _onChanged,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
