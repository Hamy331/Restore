import 'package:equatable/equatable.dart';

/// Mốc gia hạn hiển thị (thêm 15 / 30 ngày), theo giá của chuyên mục.
/// [vnd] là giá niêm yết, [credits] là giá xu sau ưu đãi gói (1 xu = 1 đ).
class DisplayDayPack extends Equatable {
  final int days;
  final int discountPercent;
  final int? vnd;
  final int? credits;

  const DisplayDayPack({
    required this.days,
    this.discountPercent = 0,
    this.vnd,
    this.credits,
  });

  factory DisplayDayPack.fromJson(Map<String, dynamic> json) => DisplayDayPack(
    days: (json['days'] as num).toInt(),
    discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
    vnd: (json['vnd'] as num?)?.toInt(),
    credits: (json['credits'] as num?)?.toInt(),
  );

  @override
  List<Object?> get props => [days, discountPercent, vnd, credits];
}

/// Thời gian hiển thị theo gói, nhận trong `GET /listings/posting-quota` (trường `display`).
///
/// - Thời hạn ban đầu theo gói Business ([displayDays]: Miễn phí / Basic 60, Growing 66, Pro 72 ngày),
///   mọi chuyên mục; lúc đăng không mua thêm ngày.
/// - Gia hạn: thêm đúng 15 hoặc 30 ngày, giá theo chuyên mục, giảm theo gói ([extendDiscountPercent]),
///   làm tròn lên, ít nhất 1 xu. Không giới hạn số lần gia hạn. Backend vẫn tính lại khi gia hạn.
class DisplayPricing extends Equatable {
  /// Mốc gia hạn mặc định (khi chuyên mục chưa có bảng mốc riêng)
  final List<DisplayDayPack> packs;

  /// Thời hạn hiển thị ban đầu theo gói (ngày)
  final int displayDays;

  /// Giảm giá (%) theo gói Business khi mua thêm ngày
  final int extendDiscountPercent;

  /// Hẹn ngày bắt đầu xa nhất (tính từ hôm nay)
  final int maxStartDelayDays;

  /// Các mốc gia hạn hợp lệ
  static const List<int> packDays = [15, 30];

  const DisplayPricing({
    this.packs = const [],
    this.displayDays = 60,
    this.extendDiscountPercent = 0,
    this.maxStartDelayDays = 14,
  });

  factory DisplayPricing.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DisplayPricing();
    return DisplayPricing(
      packs: parsePacks(json['packs']),
      displayDays: (json['displayDays'] as num?)?.toInt() ?? 60,
      extendDiscountPercent:
          (json['extendDiscountPercent'] as num?)?.toInt() ?? 0,
      maxStartDelayDays: (json['maxStartDelayDays'] as num?)?.toInt() ?? 14,
    );
  }

  /// Mốc 15 / 30 ngày từ API, sắp theo số ngày; bỏ mốc khác (app cũ / dữ liệu cũ)
  static List<DisplayDayPack> parsePacks(Object? value) => [
    for (final item in value as List? ?? const [])
      if (packDays.contains(item['days']))
        DisplayDayPack.fromJson(Map<String, dynamic>.from(item as Map)),
  ]..sort((a, b) => a.days.compareTo(b.days));

  /// Mốc có giá của chuyên mục ([categoryPacks]), không có thì dùng mốc mặc định
  List<DisplayDayPack> packsFor(List<DisplayDayPack>? categoryPacks) => [
    for (final pack
        in categoryPacks == null || categoryPacks.isEmpty
            ? packs
            : categoryPacks)
      if (packDays.contains(pack.days) &&
          ((pack.credits ?? 0) > 0 || (pack.vnd ?? 0) > 0))
        pack,
  ]..sort((a, b) => a.days.compareTo(b.days));

  /// Giá xu để thêm [days] ngày; null khi không phải mốc 15 / 30 hoặc chưa có giá
  int? creditsFor(int days, {List<DisplayDayPack>? categoryPacks}) {
    for (final pack in packsFor(categoryPacks)) {
      if (pack.days != days) continue;
      if (pack.credits case final credits? when credits > 0) return credits;
      final keep = 100 - extendDiscountPercent.clamp(0, 100);
      final credits = (pack.vnd! * keep + 99) ~/ 100;
      return credits < 1 ? 1 : credits;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    packs,
    displayDays,
    extendDiscountPercent,
    maxStartDelayDays,
  ];
}
