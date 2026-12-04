import 'package:equatable/equatable.dart';

import 'partner_poster.dart';

/// Gói thuê poster: số ngày chạy và giá (xu). Admin đổi được giá.
class PosterPackage extends Equatable {
  const PosterPackage({required this.days, required this.price});

  final int days;
  final int price;

  factory PosterPackage.fromJson(Map<String, dynamic> json) => PosterPackage(
    days: (json['days'] as num?)?.toInt() ?? 0,
    price: (json['price'] as num?)?.toInt() ?? 0,
  );

  @override
  List<Object?> get props => [days, price];
}

/// Hạn mức poster của Đối tác và lượt đã dùng
class PosterLimits extends Equatable {
  const PosterLimits({
    required this.activeLimit,
    required this.monthlyLimit,
    required this.usedThisMonth,
    required this.slotsInUse,
    this.homeSlots = 5,
    this.maxLeadDays = 14,
    this.cooldownUntil,
  });

  /// Poster chạy hoặc chờ duyệt cùng lúc; 0 = không được thuê poster
  final int activeLimit;

  /// Poster thuê mỗi tháng
  final int monthlyLimit;
  final int usedThisMonth;

  /// Poster đang giữ chỗ (chờ duyệt hoặc đã duyệt, chưa kết thúc)
  final int slotsInUse;

  /// Số chỗ poster trên banner trang chủ (dùng chung mọi Đối tác)
  final int homeSlots;

  /// Hẹn ngày bắt đầu trước tối đa bao nhiêu ngày
  final int maxLeadDays;

  /// Bị từ chối nhiều lần: khóa thuê tới lúc này
  final DateTime? cooldownUntil;

  bool get allowed => activeLimit > 0 && monthlyLimit > 0 && homeSlots > 0;
  int get monthlyLeft =>
      (monthlyLimit - usedThisMonth).clamp(0, monthlyLimit).toInt();

  factory PosterLimits.fromJson(Map<String, dynamic> json) => PosterLimits(
    activeLimit: (json['activeLimit'] as num?)?.toInt() ?? 0,
    monthlyLimit: (json['monthlyLimit'] as num?)?.toInt() ?? 0,
    usedThisMonth: (json['usedThisMonth'] as num?)?.toInt() ?? 0,
    slotsInUse: (json['slotsInUse'] as num?)?.toInt() ?? 0,
    homeSlots: (json['homeSlots'] as num?)?.toInt() ?? 5,
    maxLeadDays: (json['maxLeadDays'] as num?)?.toInt() ?? 14,
    cooldownUntil: DateTime.tryParse('${json['cooldownUntil']}')?.toLocal(),
  );

  @override
  List<Object?> get props => [
    activeLimit,
    monthlyLimit,
    usedThisMonth,
    slotsInUse,
    homeSlots,
    maxLeadDays,
    cooldownUntil,
  ];
}

/// Dữ liệu trang quản lý poster (`GET /partners/me/posters`)
class PartnerPosterOverview extends Equatable {
  const PartnerPosterOverview({
    required this.isPartner,
    required this.limits,
    required this.posters,
    this.packages = const [],
    this.paidUntil,
  });

  /// Còn là Đối tác (hết hạn vẫn xem và dừng poster cũ được)
  final bool isPartner;

  /// Hạn Professional: poster phải kết thúc trước mốc này
  final DateTime? paidUntil;
  final List<PosterPackage> packages;
  final PosterLimits limits;
  final List<PartnerPoster> posters;

  factory PartnerPosterOverview.fromJson(Map<String, dynamic> json) =>
      PartnerPosterOverview(
        isPartner: json['isPartner'] as bool? ?? false,
        paidUntil: DateTime.tryParse('${json['paidUntil']}')?.toLocal(),
        packages: [
          for (final item in json['packages'] as List? ?? const [])
            PosterPackage.fromJson(Map<String, dynamic>.from(item as Map)),
        ],
        limits: PosterLimits.fromJson(
          Map<String, dynamic>.from(json['limits'] as Map? ?? const {}),
        ),
        posters: [
          for (final item in json['posters'] as List? ?? const [])
            PartnerPoster.fromJson(Map<String, dynamic>.from(item as Map)),
        ],
      );

  PartnerPosterOverview copyWith({
    List<PartnerPoster>? posters,
    PosterLimits? limits,
  }) => PartnerPosterOverview(
    isPartner: isPartner,
    paidUntil: paidUntil,
    packages: packages,
    limits: limits ?? this.limits,
    posters: posters ?? this.posters,
  );

  @override
  List<Object?> get props => [isPartner, paidUntil, packages, limits, posters];
}

/// Kết quả kiểm tra chỗ trang chủ (`GET /partners/me/posters/availability`)
class PosterAvailability extends Equatable {
  const PosterAvailability({
    required this.startsAt,
    required this.endsAt,
    required this.price,
    required this.available,
    this.nextStartsAt,
  });

  final DateTime startsAt;
  final DateTime endsAt;
  final int price;
  final bool available;

  /// Hết chỗ thì ngày sớm nhất còn chỗ cho cùng gói
  final DateTime? nextStartsAt;

  factory PosterAvailability.fromJson(Map<String, dynamic> json) =>
      PosterAvailability(
        startsAt: DateTime.parse('${json['startsAt']}').toLocal(),
        endsAt: DateTime.parse('${json['endsAt']}').toLocal(),
        price: (json['price'] as num?)?.toInt() ?? 0,
        available: json['available'] == true,
        nextStartsAt: DateTime.tryParse('${json['nextStartsAt']}')?.toLocal(),
      );

  @override
  List<Object?> get props => [startsAt, endsAt, price, available, nextStartsAt];
}
