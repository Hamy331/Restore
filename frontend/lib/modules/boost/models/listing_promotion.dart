import 'package:equatable/equatable.dart';
import 'package:restore/core/network/media_url.dart';

import '../../listings/repositories/listings_repository.dart'
    show FeatureOption;

/// Loại quảng bá: đẩy tin 24 giờ hoặc Spotlight (Spotlight) nhiều ngày
enum PromotionKind { bump, featured }

/// Một lượt quảng bá đã mua / dùng lượt tặng của tin
class PromotionRecord extends Equatable {
  const PromotionRecord({
    required this.id,
    required this.kind,
    required this.durationDays,
    required this.free,
    required this.startsAt,
    required this.endsAt,
  });

  final String id;
  final PromotionKind kind;
  final int durationDays;

  /// Dùng lượt tặng của gói (không trừ xu)
  final bool free;
  final DateTime startsAt;
  final DateTime endsAt;

  bool isRunningAt(DateTime now) => endsAt.isAfter(now);

  factory PromotionRecord.fromJson(Map<String, dynamic> json) =>
      PromotionRecord(
        id: '${json['id']}',
        kind: json['kind'] == 'FEATURED'
            ? PromotionKind.featured
            : PromotionKind.bump,
        durationDays: (json['durationDays'] as num?)?.toInt() ?? 1,
        free: json['source'] == 'INCLUDED',
        startsAt: _date(json['startsAt']) ?? DateTime.now(),
        endsAt: _date(json['endsAt']) ?? DateTime.now(),
      );

  @override
  List<Object?> get props => [id, kind, durationDays, free, startsAt, endsAt];
}

/// Thông tin trang quảng bá một tin (`GET /listings/:id/promotion`):
/// giá đẩy tin và các gói Spotlight đã giảm theo gói tài khoản, lượt đẩy tặng
/// còn lại, số xu trong ví, hạn đang chạy và các lượt gần đây
class ListingPromotion extends Equatable {
  const ListingPromotion({
    required this.listingId,
    required this.title,
    this.price,
    this.image,
    required this.promotable,
    required this.available,
    this.discountPercent = 0,
    required this.boostCredits,
    this.boostFreeLeft = 0,
    this.boostFreePerMonth = 0,
    this.boostRunningUntil,
    this.featureRunningUntil,
    this.featureOptions = const [],
    this.history = const [],
    this.boostOptions = const [],
    this.featureProfessional = false,
    this.featureDiscountPercent = 0,
    this.placement,
  });

  final String listingId;
  final String title;
  final int? price;
  final String? image;

  /// Tin đang hiển thị nên đẩy / lên Spotlight được
  final bool promotable;

  /// Số xu đang dùng được trong ví
  final int available;
  final int discountPercent;

  /// Giá đẩy tin khi hết lượt tặng (đã giảm theo gói)
  final int boostCredits;
  final List<BoostOption> boostOptions;
  final bool featureProfessional;
  final int featureDiscountPercent;
  List<BoostOption> get bumpChoices => boostOptions.isEmpty
      ? [BoostOption(days: 1, credits: boostCost)]
      : [
          for (final option in boostOptions)
            option.days == 1 && boostFree
                ? BoostOption(days: 1, credits: 0)
                : option,
        ];
  final int boostFreeLeft;
  final int boostFreePerMonth;
  final DateTime? boostRunningUntil;
  final DateTime? featureRunningUntil;
  final List<FeatureOption> featureOptions;
  final List<PromotionRecord> history;

  /// Tin đang ở trang mấy của danh mục; null khi tin không có trong danh sách
  final ListingPlacement? placement;

  /// Lượt đẩy tiếp theo miễn phí (còn lượt tặng của gói)
  bool get boostFree => boostFreeLeft > 0;

  /// Số xu phải trả cho lượt đẩy tiếp theo
  int get boostCost => boostFree ? 0 : boostCredits;

  factory ListingPromotion.fromJson(Map<String, dynamic> json) {
    final boost = Map<String, dynamic>.from(json['boost'] as Map? ?? const {});
    final feature = Map<String, dynamic>.from(
      json['feature'] as Map? ?? const {},
    );
    return ListingPromotion(
      listingId: '${json['listingId']}',
      title: '${json['title'] ?? ''}',
      price: num.tryParse('${json['price']}')?.toInt(),
      image: json['image'] is String
          ? resolveMediaUrl(json['image'] as String)
          : null,
      promotable: json['promotable'] == true,
      available: (json['available'] as num?)?.toInt() ?? 0,
      discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
      boostCredits: (boost['credits'] as num?)?.toInt() ?? 0,
      boostOptions: [
        for (final row in boost['options'] as List? ?? const [])
          BoostOption.fromJson(Map<String, dynamic>.from(row as Map)),
      ],
      featureProfessional: feature['professional'] == true,
      featureDiscountPercent:
          (feature['discountPercent'] as num?)?.toInt() ?? 0,
      boostFreeLeft: (boost['freeLeft'] as num?)?.toInt() ?? 0,
      boostFreePerMonth: (boost['freePerMonth'] as num?)?.toInt() ?? 0,
      boostRunningUntil: _date(boost['runningUntil']),
      featureRunningUntil: _date(feature['runningUntil']),
      featureOptions: [
        for (final option in feature['options'] as List? ?? const [])
          if (option is Map)
            FeatureOption.fromJson(Map<String, dynamic>.from(option)),
      ],
      history: [
        for (final item in json['history'] as List? ?? const [])
          if (item is Map)
            PromotionRecord.fromJson(Map<String, dynamic>.from(item)),
      ],
      placement: json['placement'] is Map
          ? ListingPlacement.fromJson(
              Map<String, dynamic>.from(json['placement'] as Map),
            )
          : null,
    );
  }

  @override
  List<Object?> get props => [
    listingId,
    title,
    price,
    image,
    promotable,
    available,
    discountPercent,
    boostCredits,
    boostOptions,
    featureProfessional,
    featureDiscountPercent,
    boostFreeLeft,
    boostFreePerMonth,
    boostRunningUntil,
    featureRunningUntil,
    featureOptions,
    history,
    placement,
  ];
}

/// Vị trí của tin trên trang danh mục (thứ tự mặc định, mỗi trang [pageSize] tin):
/// đứng thứ [rank] trong [total] tin, tức trang [page] / [pages]
class ListingPlacement extends Equatable {
  const ListingPlacement({
    required this.categoryName,
    required this.rank,
    required this.total,
    required this.page,
    required this.pages,
  });

  final String categoryName;
  final int rank, total, page, pages;

  factory ListingPlacement.fromJson(Map<String, dynamic> json) {
    int number(String key) => (json[key] as num?)?.toInt() ?? 1;
    return ListingPlacement(
      categoryName: '${json['categoryName'] ?? ''}',
      rank: number('rank'),
      total: number('total'),
      page: number('page'),
      pages: number('pages'),
    );
  }

  @override
  List<Object?> get props => [categoryName, rank, total, page, pages];
}

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.tryParse('$value')?.toLocal();

class BoostOption extends Equatable {
  const BoostOption({required this.days, required this.credits});
  final int days, credits;
  factory BoostOption.fromJson(Map<String, dynamic> json) => BoostOption(
    days: (json['days'] as num).toInt(),
    credits: (json['credits'] as num).toInt(),
  );
  @override
  List<Object?> get props => [days, credits];
}
