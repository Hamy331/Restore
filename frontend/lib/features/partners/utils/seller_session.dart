import 'package:flutter/foundation.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/features/account/repositories/profile_repository.dart';

/// Nhãn người bán của tài khoản đang đăng nhập (Professional, Đối tác) cho
/// menu nút giữa. Đi theo hợp đồng Professional và hồ sơ Đối tác, không theo
/// gói Business.
class SellerSession {
  SellerSession._();

  static final ValueNotifier<bool> isProfessional = ValueNotifier(false);
  static final ValueNotifier<bool> isPartner = ValueNotifier(false);
  static String? _userId;
  static int _revision = 0;

  static bool isForUser(String? userId) => userId != null && userId == _userId;

  /// Tải nhãn của phiên hiện tại và bỏ phản hồi từ phiên đã thay đổi.
  static Future<void> refresh(String? userId) async {
    final revision = ++_revision;
    if (_userId != userId) {
      _userId = userId;
      isProfessional.value = false;
      isPartner.value = false;
    }
    if (userId == null || AppEnvironment.useMockData) return;
    try {
      final me = await ApiProfileRepository().getMe();
      if (_revision != revision || me.id != userId) return;
      isProfessional.value = me.isProfessional;
      isPartner.value = me.isPartner;
    } catch (_) {}
  }
}
