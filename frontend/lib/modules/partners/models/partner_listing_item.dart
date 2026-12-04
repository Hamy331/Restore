import 'package:equatable/equatable.dart';
import 'package:restore/data/models/partner_model.dart';
import 'package:restore/shared/models/listing_card_item.dart';

/// Tin kèm Đối tác bán nó, cho các thẻ lớn cần hiện ảnh đại diện và tên Đối
/// tác (VD "Hàng mới của Đối tác"). API trả về thẻ tin cùng khoá `partner`.
class PartnerListingItem extends Equatable {
  final ListingCardItem item;
  final PartnerModel? partner;

  const PartnerListingItem({required this.item, this.partner});

  factory PartnerListingItem.fromJson(Map<String, dynamic> json) =>
      PartnerListingItem(
        item: ListingCardItem.fromJson(json),
        partner: json['partner'] is Map
            ? PartnerModel.fromJson(
                Map<String, dynamic>.from(json['partner'] as Map),
              )
            : null,
      );

  PartnerListingItem copyWith({ListingCardItem? item}) =>
      PartnerListingItem(item: item ?? this.item, partner: partner);

  @override
  List<Object?> get props => [item, partner];
}
