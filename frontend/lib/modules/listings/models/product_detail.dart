import 'package:equatable/equatable.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/data/models/enums/listing_status.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/data/models/user_model.dart';

/// Dữ liệu trang chi tiết sản phẩm (`GET /listings/:id`): bản ghi Listing
/// kèm người bán, danh mục và vài trường server đã tính sẵn cho người xem.
class ProductDetail extends Equatable {
  final ListingModel listing;
  final UserModel seller;

  /// Danh mục kèm schema thuộc tính để hiển thị "Thông tin chi tiết"
  final CategoryModel? category;

  /// Khu vực công khai (chỉ phường/xã + tỉnh/thành), VD "Phường Võ Thị Sáu, TP.HCM"
  final String areaLabel;

  /// Món người bán muốn đổi lấy (khi tin nhận trao đổi)
  final String? exchangeWish;

  /// Số tin người bán đang hiển thị
  final int sellerActiveListings;
  final int? sellerSoldCount;
  final DateTime? sellerLastActive;
  final String? sellerPlanTier;

  final bool isFavorite;

  /// Người xem chính là người đăng tin
  final bool isOwner;

  /// Tin đã bán / không còn hiển thị trong lúc đang xem (tải lại bị 404),
  /// null khi tin vẫn hiển thị
  final ListingStatus? goneStatus;

  const ProductDetail({
    required this.listing,
    required this.seller,
    required this.areaLabel,
    this.category,
    this.exchangeWish,
    this.sellerActiveListings = 0,
    this.sellerSoldCount,
    this.sellerLastActive,
    this.sellerPlanTier,
    this.isFavorite = false,
    this.isOwner = false,
    this.goneStatus,
  });

  /// Còn mua / trả giá / đổi được không
  bool get isAvailable =>
      goneStatus == null && listing.status == ListingStatus.available;

  /// Trạng thái hiện tại của tin, kể cả khi tin vừa bị bán / ẩn lúc đang xem
  ListingStatus get status => goneStatus ?? listing.status;

  /// Gửi được đề nghị: mọi tin có bán và có giá (tin chỉ trao đổi, đồ cho
  /// tặng thì không). Giá cố định: đề nghị là yêu cầu mua đúng giá đăng.
  bool get canMakeOffer =>
      listing.allowSale && !listing.isFree && listing.price != null;

  /// Được trả giá (bớt giá): tin có đề nghị và không phải giá cố định
  bool get canNegotiate => canMakeOffer && listing.isNegotiable;

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    final seller = json['seller'];
    final category = json['category'];
    final wish = (json['exchangeWish'] as String?)?.trim();
    return ProductDetail(
      listing: ListingModel.fromJson(json),
      seller: UserModel.fromJson(Map<String, dynamic>.from(seller as Map)),
      category: category is Map
          ? CategoryModel.fromJson(Map<String, dynamic>.from(category))
          : null,
      areaLabel: json['areaLabel'] as String? ?? '',
      sellerSoldCount: (json['sellerSoldCount'] as num?)?.toInt(),
      sellerLastActive: DateTime.tryParse('${(seller)['lastActiveAt']}'),
      sellerPlanTier: json['sellerPlanTier'] as String?,
      exchangeWish: wish == null || wish.isEmpty ? null : wish,
      sellerActiveListings:
          (json['sellerActiveListings'] as num?)?.toInt() ?? 0,
      isFavorite: json['isFavorite'] as bool? ?? false,
      isOwner: json['isOwner'] as bool? ?? false,
    );
  }

  ProductDetail copyWith({bool? isFavorite, ListingStatus? goneStatus}) =>
      ProductDetail(
        listing: listing,
        seller: seller,
        category: category,
        areaLabel: areaLabel,
        exchangeWish: exchangeWish,
        sellerActiveListings: sellerActiveListings,
        sellerSoldCount: sellerSoldCount,
        sellerLastActive: sellerLastActive,
        sellerPlanTier: sellerPlanTier,
        isFavorite: isFavorite ?? this.isFavorite,
        isOwner: isOwner,
        goneStatus: goneStatus ?? this.goneStatus,
      );

  @override
  List<Object?> get props => [
    listing,
    seller,
    category,
    areaLabel,
    exchangeWish,
    sellerActiveListings,
    sellerSoldCount,
    sellerLastActive,
    sellerPlanTier,
    isFavorite,
    isOwner,
    goneStatus,
  ];
}
