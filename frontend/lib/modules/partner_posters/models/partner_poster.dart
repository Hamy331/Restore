import 'package:equatable/equatable.dart';

/// Trạng thái hiển thị của poster (backend tính từ status + khung giờ)
enum PartnerPosterState {
  pending('PENDING'),
  scheduled('SCHEDULED'),
  running('RUNNING'),
  ended('ENDED'),
  rejected('REJECTED'),
  stopped('STOPPED');

  const PartnerPosterState(this.apiValue);

  final String apiValue;

  static PartnerPosterState fromApi(String? value) => values.firstWhere(
    (state) => state.apiValue == value,
    orElse: () => PartnerPosterState.pending,
  );

  /// Còn sửa nội dung được: chỉ khi đang chờ duyệt (lịch và gói giữ nguyên)
  bool get editable => this == pending;

  /// Hủy được và hoàn đủ xu: chưa chạy
  bool get refundable => this == pending || this == scheduled;

  /// Còn dừng / hủy được
  bool get stoppable => this == pending || this == scheduled || this == running;
}

/// Lý do admin từ chối poster
enum PosterRejectReason {
  wrongSize('WRONG_SIZE'),
  misleadingPrice('MISLEADING_PRICE'),
  brandMisuse('BRAND_MISUSE'),
  prohibited('PROHIBITED'),
  tooMuchText('TOO_MUCH_TEXT'),
  other('OTHER');

  const PosterRejectReason(this.apiValue);

  final String apiValue;

  static PosterRejectReason? fromApi(String? value) {
    for (final reason in values) {
      if (reason.apiValue == value) return reason;
    }
    return null;
  }
}

/// Tin của Đối tác mà poster mở khi bấm vào
class PosterListingRef extends Equatable {
  const PosterListingRef({
    required this.id,
    required this.title,
    this.image,
    this.available = true,
  });

  final String id;
  final String title;
  final String? image;

  /// Tin còn đang bán không (tin đã bán / ẩn thì poster mở trang cá nhân Đối tác)
  final bool available;

  factory PosterListingRef.fromJson(Map<String, dynamic> json) =>
      PosterListingRef(
        id: '${json['id']}',
        title: json['title'] as String? ?? '',
        image: json['image'] as String?,
        available: json['available'] as bool? ?? true,
      );

  @override
  List<Object?> get props => [id, title, image, available];
}

/// Một poster của Đối tác trong trang quản lý (`GET /partners/me/posters`)
class PartnerPoster extends Equatable {
  const PartnerPoster({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.state,
    this.startsAt,
    this.endsAt,
    this.days,
    this.priceCredits = 0,
    this.listing,
    this.rejectReason,
    this.rejectNote,
    this.createdAt,
  });

  final String id;
  final String title;

  /// Ảnh 2:1 Đối tác tự thiết kế (đường dẫn `/api/v1/media/posters/...` hoặc asset)
  final String imageUrl;
  final PartnerPosterState state;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? days;

  /// Số xu đã trả cho gói (giữ khi chờ duyệt, tiêu hẳn khi duyệt)
  final int priceCredits;
  final PosterListingRef? listing;
  final PosterRejectReason? rejectReason;
  final String? rejectNote;
  final DateTime? createdAt;

  factory PartnerPoster.fromJson(Map<String, dynamic> json) => PartnerPoster(
    id: '${json['id']}',
    title: json['title'] as String? ?? '',
    imageUrl: json['imageUrl'] as String? ?? '',
    state: PartnerPosterState.fromApi(json['state'] as String?),
    startsAt: DateTime.tryParse('${json['startsAt']}')?.toLocal(),
    endsAt: DateTime.tryParse('${json['endsAt']}')?.toLocal(),
    days: (json['days'] as num?)?.toInt(),
    priceCredits: (json['priceCredits'] as num?)?.toInt() ?? 0,
    listing: json['listing'] is Map
        ? PosterListingRef.fromJson(
            Map<String, dynamic>.from(json['listing'] as Map),
          )
        : null,
    rejectReason: PosterRejectReason.fromApi(json['rejectReason'] as String?),
    rejectNote: json['rejectNote'] as String?,
    createdAt: DateTime.tryParse('${json['createdAt']}')?.toLocal(),
  );

  PartnerPoster copyWith({PartnerPosterState? state, DateTime? endsAt}) =>
      PartnerPoster(
        id: id,
        title: title,
        imageUrl: imageUrl,
        state: state ?? this.state,
        startsAt: startsAt,
        endsAt: endsAt ?? this.endsAt,
        days: days,
        priceCredits: priceCredits,
        listing: listing,
        rejectReason: rejectReason,
        rejectNote: rejectNote,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [
    id,
    title,
    imageUrl,
    state,
    startsAt,
    endsAt,
    days,
    priceCredits,
    listing,
    rejectReason,
    rejectNote,
    createdAt,
  ];
}
