import 'package:flutter/widgets.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';
import 'package:restore/l10n/app_localizations.dart';

/// Nút tròn xoè ra quanh nút giữa thanh điều hướng của tài khoản có gói trả
/// phí, người bán Professional hoặc Đối tác. Tài khoản cá nhân không có menu
/// này, nút giữa vẫn là dấu + mở luồng đăng tin.
enum ShellQuickAction {
  /// Đăng tin bán như nút + thường
  post,

  /// Thuê poster Đối tác trên banner trang chủ
  poster,

  /// Đẩy tin đang hiển thị lên đầu
  boost,

  /// Thống kê lượt xem, lượt quan tâm
  stats;

  IconData get icon => switch (this) {
    post => AppIcons.add,
    poster => AppIcons.posterPromo,
    boost => AppIcons.boost,
    stats => AppIcons.stats,
  };

  String label(AppLocalizations l10n) => switch (this) {
    post => l10n.quickActionPost,
    poster => l10n.quickActionPoster,
    boost => l10n.quickActionBoost,
    stats => l10n.quickActionStats,
  };

  /// Nút nổi bật (tô cam) trong menu: quyền lợi chính
  bool get highlighted => this == poster;

  /// Các nút xếp từ trái sang phải trên vòng cung. Đối tác có Poster; cả Đối tác,
  /// Professional hoặc gói trả phí có Đẩy tin, Thống kê. Danh
  /// sách rỗng nghĩa là nút giữa chỉ là dấu + thường.
  static List<ShellQuickAction> forAccount(
    SubscriptionPlan plan, {
    bool isProfessional = false,
    bool isPartner = false,
  }) {
    if (isPartner) return const [post, poster, boost, stats];
    return isProfessional || plan != SubscriptionPlan.personal
        ? const [post, boost, stats]
        : const [];
  }
}
