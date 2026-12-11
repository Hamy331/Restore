import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/utils/helpers/t_snackbar_helper.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_state.dart';
import 'package:restore/services/phone_otp_service.dart';

import '../bloc/user_profile/user_profile_cubit.dart';
import '../repositories/profile_repository.dart';
import '../views/edit_profile/widgets/phone_verify_flow.dart';

/// Đăng tin, nhắn tin, trả giá cần số điện thoại đã xác minh (máy chủ trả
/// 403 `PHONE_NOT_VERIFIED`). Hỏi người dùng có xác minh ngay không rồi mở
/// luồng OTP; trả true nếu đã xác minh xong.
Future<bool> showPhoneVerificationPrompt(
  BuildContext context, {
  ProfileRepository? repository,
  PhoneOtpService? otp,
}) async {
  final l = AppLocalizations.of(context)!;
  final verify = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      icon: const Icon(Icons.phone_iphone_rounded),
      title: Text(l.phoneRequiredTitle),
      content: Text(l.phoneRequiredBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: Text(l.phoneRequiredLater),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: Text(l.phoneRequiredVerify),
        ),
      ],
    ),
  );
  if (verify != true || !context.mounted) return false;

  final service = otp ?? FirebasePhoneOtpService();
  if (!service.supported) {
    TSnackBarHelper.showError(context, message: l.phoneRequiredUnsupported);
    return false;
  }
  final cubit = UserProfileCubit(repository ?? ApiProfileRepository());
  try {
    await cubit.load();
    if (!context.mounted) return false;
    final verified = await showPhoneVerifyFlow(
      context,
      cubit,
      cubit.state.profile?.phone,
      otp: service,
    );
    if (verified == null || !context.mounted) return false;
    TSnackBarHelper.showSuccess(
      context,
      message: l.phoneRequiredDone(verified),
    );
    return true;
  } finally {
    unawaited(cubit.close());
  }
}

/// Kiểm tra trước khi vào luồng đăng tin, để không phải điền xong mới bị chặn.
/// Không tải được hồ sơ (mất mạng…) thì cho đi tiếp, máy chủ vẫn chặn khi gửi.
/// [repository] mặc định lấy từ context (test cấp bản giả), không có thì gọi API.
Future<bool> ensurePhoneVerified(
  BuildContext context, {
  ProfileRepository? repository,
  PhoneOtpService? otp,
}) async {
  // Admin không bị chặn (máy chủ cũng miễn)
  final auth = context.read<AuthBloc?>()?.state;
  if (auth is AuthAuthenticated && auth.isAdmin) return true;
  final profiles =
      repository ??
      context.read<ProfileRepository?>() ??
      ApiProfileRepository();
  final cubit = UserProfileCubit(profiles);
  try {
    await cubit.load();
  } finally {
    unawaited(cubit.close());
  }
  final profile = cubit.state.profile;
  if (profile == null || profile.phoneVerified) return true;
  if (!context.mounted) return false;
  return showPhoneVerificationPrompt(context, repository: profiles, otp: otp);
}

/// Nghe [events] ở gốc app: mỗi lần máy chủ chặn
/// vì chưa xác minh số thì mời xác minh (một hộp thoại tại một thời điểm).
class PhoneVerificationListener extends StatefulWidget {
  const PhoneVerificationListener({
    super.key,
    required this.router,
    required this.child,
    required this.events,
  });

  /// Router của app: lấy context dưới MaterialApp để mở hộp thoại
  final GoRouter router;
  final Widget child;

  /// Máy chủ chặn vì chưa xác minh số: main.dart truyền luồng
  /// phoneVerificationRequired của lớp mạng, test truyền stream riêng
  final Stream<void> events;

  @override
  State<PhoneVerificationListener> createState() =>
      _PhoneVerificationListenerState();
}

class _PhoneVerificationListenerState extends State<PhoneVerificationListener> {
  StreamSubscription<void>? _subscription;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _subscription = widget.events.listen((_) => _prompt());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _prompt() async {
    final appContext = widget
        .router
        .routerDelegate
        .navigatorKey
        .currentState
        ?.overlay
        ?.context;
    if (_open || appContext == null || !appContext.mounted) return;
    _open = true;
    try {
      await showPhoneVerificationPrompt(appContext);
    } finally {
      _open = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
