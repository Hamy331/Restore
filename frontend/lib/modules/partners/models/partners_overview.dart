import 'package:equatable/equatable.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/data/models/partner_model.dart';
import 'package:restore/data/models/running_poster_model.dart';
import 'package:restore/shared/models/listing_card_item.dart';

import 'partner_listing_item.dart';

/// Một Đối tác cùng vài sản phẩm tiêu biểu, hiện thành một khối trên trang
/// Đối Tác RoundStore
class PartnerShowcase extends Equatable {
  final PartnerModel partner;
  final List<ListingCardItem> listings;

  const PartnerShowcase({required this.partner, required this.listings});

  factory PartnerShowcase.fromJson(Map<String, dynamic> json) =>
      PartnerShowcase(
        partner: PartnerModel.fromJson(
          Map<String, dynamic>.from(json['partner'] as Map),
        ),
        listings: [
          for (final listing in json['listings'] as List? ?? const [])
            ListingCardItem.fromJson(Map<String, dynamic>.from(listing as Map)),
        ],
      );

  PartnerShowcase copyWith({
    PartnerModel? partner,
    List<ListingCardItem>? listings,
  }) => PartnerShowcase(
    partner: partner ?? this.partner,
    listings: listings ?? this.listings,
  );

  @override
  List<Object?> get props => [partner, listings];
}

/// Mọi khu của trang Đối Tác RoundStore trừ lưới "Tất cả sản phẩm", nhận từ
/// `GET /partners/overview` trong một lần gọi.
class PartnersOverview extends Equatable {
  /// Số Đối tác và số tin đang bán của các Đối tác
  final int partnerCount;
  final int listingCount;

  /// Danh mục có tin của Đối tác, làm chip lọc lưới sản phẩm
  final List<CategoryModel> categories;

  /// Poster Đối tác đang chạy
  final List<RunningPosterModel> posters;

  /// "Đối tác nổi bật": nhiều người theo dõi nhất
  final List<PartnerModel> famousPartners;

  /// "Mới gia nhập": vừa được duyệt, mới nhất trước
  final List<PartnerModel> newPartners;

  /// "Hàng mới": tin mới của các Đối tác
  final List<PartnerListingItem> newReleases;

  /// "Sản phẩm theo Đối tác": vài sản phẩm tiêu biểu của từng Đối tác
  final List<PartnerShowcase> showcases;

  const PartnersOverview({
    this.partnerCount = 0,
    this.listingCount = 0,
    this.categories = const [],
    this.posters = const [],
    this.famousPartners = const [],
    this.newPartners = const [],
    this.newReleases = const [],
    this.showcases = const [],
  });

  factory PartnersOverview.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) fromJson) => [
      for (final item in json[key] as List? ?? const [])
        fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    final stats = json['stats'];
    int stat(String key) =>
        stats is Map ? (stats[key] as num?)?.toInt() ?? 0 : 0;
    return PartnersOverview(
      partnerCount: stat('partnerCount'),
      listingCount: stat('listingCount'),
      categories: list('categories', CategoryModel.fromJson),
      posters: RunningPosterModel.listFromJson(json['posters']),
      famousPartners: list('famousPartners', PartnerModel.fromJson),
      newPartners: list('newPartners', PartnerModel.fromJson),
      newReleases: list('newReleases', PartnerListingItem.fromJson),
      showcases: list('showcases', PartnerShowcase.fromJson),
    );
  }

  bool get isEmpty =>
      famousPartners.isEmpty && newPartners.isEmpty && showcases.isEmpty;

  /// Cập nhật trạng thái theo dõi của Đối tác [partnerId] ở mọi khu
  PartnersOverview withFollowing(String partnerId, bool following) {
    PartnerModel update(PartnerModel item) =>
        item.id == partnerId ? item.withFollowing(following) : item;
    return copyWith(
      famousPartners: [for (final item in famousPartners) update(item)],
      newPartners: [for (final item in newPartners) update(item)],
      showcases: [
        for (final showcase in showcases)
          showcase.copyWith(partner: update(showcase.partner)),
      ],
    );
  }

  /// Cập nhật trạng thái lưu tin ở mọi khu có thẻ sản phẩm
  PartnersOverview withFavorite(String listingId, bool favorite) {
    ListingCardItem update(ListingCardItem item) => item.listing.id == listingId
        ? item.copyWith(isFavorite: favorite)
        : item;
    return copyWith(
      newReleases: [
        for (final product in newReleases)
          product.copyWith(item: update(product.item)),
      ],
      showcases: [
        for (final showcase in showcases)
          showcase.copyWith(
            listings: [for (final item in showcase.listings) update(item)],
          ),
      ],
    );
  }

  PartnersOverview copyWith({
    List<PartnerModel>? famousPartners,
    List<PartnerModel>? newPartners,
    List<PartnerListingItem>? newReleases,
    List<PartnerShowcase>? showcases,
  }) => PartnersOverview(
    partnerCount: partnerCount,
    listingCount: listingCount,
    categories: categories,
    posters: posters,
    famousPartners: famousPartners ?? this.famousPartners,
    newPartners: newPartners ?? this.newPartners,
    newReleases: newReleases ?? this.newReleases,
    showcases: showcases ?? this.showcases,
  );

  @override
  List<Object?> get props => [
    partnerCount,
    listingCount,
    categories,
    posters,
    famousPartners,
    newPartners,
    newReleases,
    showcases,
  ];
}
