import 'package:equatable/equatable.dart';
import 'package:restore/data/models/enums/shop_verification_type.dart';
import 'package:restore/data/models/shop_opening_hours.dart';

/// Một dòng của bảng Shop (đề xuất, xem `backend/docs/trusted-shops.md`):
/// gian hàng của một tài khoản bán, chỉ hiện ở "Shop uy tín" khi đã được
/// xác minh. Tên khoá JSON giống tên cột (camelCase).
class ShopModel extends Equatable {
  final String id;

  /// Tài khoản (User) quản lý shop. Theo dõi shop = theo dõi tài khoản này.
  final String ownerId;

  /// Username của chủ shop (shop và chủ shop là một mục khi tìm kiếm)
  final String? ownerUsername;
  final String name;

  /// Tên tự đặt; chuỗi rỗng nghĩa là dùng tên hiển thị của chủ shop.
  /// Null dành cho API cũ chưa gửi trường này.
  final String? nameOverride;

  /// Câu giới thiệu ngắn hiện trên thẻ shop
  final String tagline;
  final String description;

  /// Ảnh logo / ảnh bìa: URL từ API, null thì app vẽ logo chữ và nền màu
  final String? logoUrl;
  final String? coverUrl;

  /// Màu nhận diện dạng hex (VD "#2B63C6") cho logo chữ và nền bìa
  final String? accentColor;

  /// null là shop chưa được xác minh (không hiện ở Shop uy tín)
  final ShopVerificationType? verificationType;
  final DateTime? verifiedAt;

  /// Mã chứng nhận RoundStore cấp, VD "RS-2026-00128"
  final String? certificateCode;

  /// Danh mục shop bán (Category.id)
  final List<String> categoryIds;

  /// Địa chỉ hiển thị, VD "Quận 1, TP. Hồ Chí Minh"
  final String? address;

  /// Giờ mở cửa theo thứ, rỗng = shop chưa đặt
  final List<ShopOpeningDay> openingHours;

  /// Liên hệ công khai (mục Thông tin doanh nghiệp), null = chưa đặt
  final String? contactPhone, businessEmail, website;
  final double ratingAverage;
  final int ratingCount;
  final int followerCount;

  /// Số tin đang bán (AVAILABLE)
  final int listingCount;
  final int soldCount;
  final DateTime? createdAt;

  const ShopModel({
    required this.id,
    required this.name,
    this.nameOverride,
    this.ownerId = '',
    this.ownerUsername,
    this.tagline = '',
    this.description = '',
    this.logoUrl,
    this.coverUrl,
    this.accentColor,
    this.verificationType,
    this.verifiedAt,
    this.certificateCode,
    this.categoryIds = const [],
    this.address,
    this.openingHours = const [],
    this.contactPhone,
    this.businessEmail,
    this.website,
    this.ratingAverage = 0,
    this.ratingCount = 0,
    this.followerCount = 0,
    this.listingCount = 0,
    this.soldCount = 0,
    this.createdAt,
  });

  bool get isVerified => verificationType != null;

  factory ShopModel.fromJson(Map<String, dynamic> json) => ShopModel(
    id: '${json['id']}',
    ownerId: '${json['ownerId'] ?? ''}',
    ownerUsername: json['ownerUsername'] as String?,
    name: json['name'] as String? ?? '',
    nameOverride: json['nameOverride'] as String?,
    tagline: json['tagline'] as String? ?? '',
    description: json['description'] as String? ?? '',
    logoUrl: json['logoUrl'] as String?,
    coverUrl: json['coverUrl'] as String?,
    accentColor: json['accentColor'] as String?,
    verificationType: ShopVerificationType.fromApi(
      json['verificationType'] as String?,
    ),
    verifiedAt: DateTime.tryParse('${json['verifiedAt']}'),
    certificateCode: json['certificateCode'] as String?,
    categoryIds: [
      for (final id in json['categoryIds'] as List? ?? const []) '$id',
    ],
    address: json['address'] as String?,
    openingHours: ShopOpeningDay.listFromJson(json['openingHours']),
    contactPhone: json['contactPhone'] as String?,
    businessEmail: json['businessEmail'] as String?,
    website: json['website'] as String?,
    ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0,
    ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    followerCount: (json['followerCount'] as num?)?.toInt() ?? 0,
    listingCount: (json['listingCount'] as num?)?.toInt() ?? 0,
    soldCount: (json['soldCount'] as num?)?.toInt() ?? 0,
    createdAt: DateTime.tryParse('${json['createdAt']}'),
  );

  ShopModel copyWith({int? followerCount}) => ShopModel(
    id: id,
    ownerId: ownerId,
    ownerUsername: ownerUsername,
    name: name,
    nameOverride: nameOverride,
    tagline: tagline,
    description: description,
    logoUrl: logoUrl,
    coverUrl: coverUrl,
    accentColor: accentColor,
    verificationType: verificationType,
    verifiedAt: verifiedAt,
    certificateCode: certificateCode,
    categoryIds: categoryIds,
    address: address,
    openingHours: openingHours,
    contactPhone: contactPhone,
    businessEmail: businessEmail,
    website: website,
    ratingAverage: ratingAverage,
    ratingCount: ratingCount,
    followerCount: followerCount ?? this.followerCount,
    listingCount: listingCount,
    soldCount: soldCount,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    ownerId,
    ownerUsername,
    name,
    nameOverride,
    tagline,
    description,
    logoUrl,
    coverUrl,
    accentColor,
    verificationType,
    verifiedAt,
    certificateCode,
    categoryIds,
    address,
    openingHours,
    contactPhone,
    businessEmail,
    website,
    ratingAverage,
    ratingCount,
    followerCount,
    listingCount,
    soldCount,
    createdAt,
  ];
}
