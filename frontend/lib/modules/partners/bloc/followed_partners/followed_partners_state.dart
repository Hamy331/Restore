import 'package:equatable/equatable.dart';

import '../../models/followed_partner.dart';

class FollowedPartnersState extends Equatable {
  const FollowedPartnersState({
    this.partners = const [],
    this.page = 0,
    this.hasMore = false,
    this.total = 0,
    this.loading = true,
    this.failed = false,
    this.actionFailed = false,
  });

  /// Đối tác đã bỏ theo dõi vẫn ở lại danh sách (nút chuyển thành "Theo dõi")
  /// tới lần tải lại sau, để lỡ tay bấm thì theo dõi lại được ngay.
  final List<FollowedPartner> partners;
  final int page;
  final bool hasMore;

  /// Tổng số Đối tác đang theo dõi theo API
  final int total;
  final bool loading, failed;

  /// Chỉ đúng ở một lần emit để thông báo lỗi hiện một lần
  final bool actionFailed;

  FollowedPartnersState copyWith({
    List<FollowedPartner>? partners,
    int? page,
    bool? hasMore,
    int? total,
    bool? loading,
    bool? failed,
    bool actionFailed = false,
  }) => FollowedPartnersState(
    partners: partners ?? this.partners,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    total: total ?? this.total,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    actionFailed: actionFailed,
  );

  @override
  List<Object?> get props => [
    partners,
    page,
    hasMore,
    total,
    loading,
    failed,
    actionFailed,
  ];
}
