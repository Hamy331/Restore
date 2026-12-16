import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';

/// Số giây còn phải chờ trước khi được gửi lại mã OTP (máy chủ cũng chặn gửi
/// lại trong 60 giây). Chỉ đếm giờ, không gọi API: `OtpForm` dùng nó.
class OtpCountdownState extends Equatable {
  const OtpCountdownState(this.secondsRemaining);

  final int secondsRemaining;

  /// mm:ss
  String get formattedTime {
    final minutes = secondsRemaining ~/ 60;
    final seconds = secondsRemaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Hết giờ chờ: được bấm "Gửi lại"
  bool get canResend => secondsRemaining == 0;

  @override
  List<Object> get props => [secondsRemaining];
}

class OtpCountdownCubit extends Cubit<OtpCountdownState>
    with SafeEmit<OtpCountdownState> {
  OtpCountdownCubit() : super(const OtpCountdownState(resendSeconds));

  static const resendSeconds = 60;

  Timer? _timer;

  /// Bắt đầu (lại) đếm ngược: lúc mở trang và sau mỗi lần gửi lại mã
  void start() {
    _timer?.cancel();
    emit(const OtpCountdownState(resendSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.secondsRemaining > 0) {
        emit(OtpCountdownState(state.secondsRemaining - 1));
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
