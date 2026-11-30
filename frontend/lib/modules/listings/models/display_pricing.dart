import 'package:equatable/equatable.dart';

/// Mốc mua thêm ngày hiển thị (30 / 60 ngày), theo giá của chuyên mục.
class DisplayDayPack extends Equatable {
  final int days;
  final int discountPercent;
  final int? vnd;

  const DisplayDayPack({
    required this.days,
    this.discountPercent = 0,
    this.vnd,
  });

  factory DisplayDayPack.fromJson(Map<String, dynamic> json) => DisplayDayPack(
    days: (json['days'] as num).toInt(),
    discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
    vnd: (json['vnd'] as num?)?.toInt(),
  );

  @override
  List<Object?> get props => [days, discountPercent, vnd];
}

/// Một mốc gợi ý thay cho số ngày lẻ
class SuggestedDayPack extends Equatable {
  final int days;
  final int credits;

  const SuggestedDayPack({required this.days, required this.credits});

  @override
  List<Object?> get props => [days, credits];
}

/// Cách tính giá ngày hiển thị của gói tài khoản, nhận trong
/// `GET /listings/posting-quota` (trường `display`). Cùng công thức với
/// backend (display-pricing.ts) để báo giá ngay khi chọn ngày; backend vẫn
/// tính lại khi đăng / gia hạn.
///
/// Giá ngày lẻ dựa trên mốc ngắn nhất. Giá đồng được giảm theo gói trước
/// khi đổi sang xu và làm tròn lên. Backend vẫn quyết định số tiền thanh toán.
class DisplayPricing extends Equatable {
  final List<DisplayDayPack> packs;

  /// Phần trăm ngày miễn phí, dùng khi dữ liệu chưa được backend tính sẵn.
  final int freeDaysPercent;

  /// Giảm giá (%) khi mua thêm ngày
  final int extendDiscountPercent;

  /// Gói được bật tự gia hạn 30 ngày
  final bool autoExtend;

  /// Hẹn ngày bắt đầu xa nhất (tính từ hôm nay)
  final int maxStartDelayDays;

  /// Số ngày mỗi lần tự gia hạn
  static const int autoExtendDays = 30;

  const DisplayPricing({
    this.packs = defaultPacks,
    this.freeDaysPercent = 100,
    this.extendDiscountPercent = 0,
    this.autoExtend = false,
    this.maxStartDelayDays = 14,
  });

  static const List<DisplayDayPack> defaultPacks = [
    DisplayDayPack(days: 30),
    DisplayDayPack(days: 60),
  ];

  factory DisplayPricing.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DisplayPricing();
    final packs = [
      for (final item in json['packs'] as List? ?? const [])
        if (item['days'] == 30 || item['days'] == 60)
          DisplayDayPack.fromJson(Map<String, dynamic>.from(item as Map)),
    ]..sort((a, b) => a.days.compareTo(b.days));
    return DisplayPricing(
      packs: packs,
      freeDaysPercent: (json['freeDaysPercent'] as num?)?.toInt() ?? 100,
      extendDiscountPercent:
          (json['extendDiscountPercent'] as num?)?.toInt() ?? 0,
      autoExtend: json['autoExtend'] == true,
      maxStartDelayDays: (json['maxStartDelayDays'] as num?)?.toInt() ?? 14,
    );
  }

  static int _percent(int value) => value.clamp(0, 100);

  /// Làm tròn xuống như backend; category.displayDays từ API đã tính sẵn ưu đãi.
  int freeDaysFor(int baseDays, {required int maxDisplayDays}) =>
      ((baseDays * freeDaysPercent) ~/ 100).clamp(1, maxDisplayDays);

  List<DisplayDayPack> _packs(List<DisplayDayPack>? categoryPacks) => [
    for (final pack
        in categoryPacks == null || categoryPacks.isEmpty
            ? packs
            : categoryPacks)
      if (pack.days == 30 || pack.days == 60) pack,
  ]..sort((a, b) => a.days.compareTo(b.days));

  DisplayDayPack? packFor(int days, {List<DisplayDayPack>? categoryPacks}) {
    for (final pack in _packs(categoryPacks)) {
      if (pack.days == days) return pack;
    }
    return null;
  }

  /// Giá xu cho [days] ngày thêm với giá 30 ngày [dayPackCredits] của chuyên mục
  int extraDaysCredits(
    int days,
    int dayPackCredits, {
    bool usePack = true,
    List<DisplayDayPack>? categoryPacks,
  }) {
    if (days <= 0) return 0;
    if (categoryPacks?.isEmpty == true && dayPackCredits <= 0) return 0;
    final prices = _packs(
      categoryPacks,
    ).where((pack) => pack.vnd != null && pack.vnd! > 0).toList();
    if (prices.isNotEmpty) {
      final exact = usePack ? packFor(days, categoryPacks: prices) : null;
      final keep = 100 - _percent(extendDiscountPercent);
      final numerator = exact != null
          ? exact.vnd! * keep
          : prices.first.vnd! * days * keep;
      final denominator = exact != null ? 100000 : prices.first.days * 100000;
      final credits = (numerator + denominator - 1) ~/ denominator;
      return credits < 1 ? 1 : credits;
    }
    if (dayPackCredits <= 0) return 0;
    final pack = usePack
        ? packFor(days, categoryPacks: categoryPacks)?.discountPercent ?? 0
        : 0;
    // Tương thích API cũ chỉ gửi giá xu và phần trăm giảm của từng mốc.
    final numerator =
        days *
        dayPackCredits *
        (100 - _percent(pack)) *
        (100 - _percent(extendDiscountPercent));
    final credits = (numerator + 299999) ~/ 300000;
    return credits < 1 ? 1 : credits;
  }

  /// Số xu tiết kiệm khi [days] đúng một mốc (0 nếu không phải mốc)
  int packSaving(
    int days,
    int dayPackCredits, {
    List<DisplayDayPack>? categoryPacks,
  }) {
    if (packFor(days, categoryPacks: categoryPacks) == null) return 0;
    return extraDaysCredits(
          days,
          dayPackCredits,
          usePack: false,
          categoryPacks: categoryPacks,
        ) -
        extraDaysCredits(days, dayPackCredits, categoryPacks: categoryPacks);
  }

  /// Mốc nhỏ nhất dài hơn [days], không quá [maxDays], mà giá không cao hơn
  SuggestedDayPack? suggestedPack(
    int days,
    int maxDays,
    int dayPackCredits, {
    List<DisplayDayPack>? categoryPacks,
  }) {
    if (days <= 0 || packFor(days, categoryPacks: categoryPacks) != null) {
      return null;
    }
    final price = extraDaysCredits(
      days,
      dayPackCredits,
      categoryPacks: categoryPacks,
    );
    for (final pack in _packs(categoryPacks)) {
      if (pack.days <= days || pack.days > maxDays) continue;
      final credits = extraDaysCredits(
        pack.days,
        dayPackCredits,
        categoryPacks: categoryPacks,
      );
      if (credits <= price) {
        return SuggestedDayPack(days: pack.days, credits: credits);
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [
    packs,
    freeDaysPercent,
    extendDiscountPercent,
    autoExtend,
    maxStartDelayDays,
  ];
}
