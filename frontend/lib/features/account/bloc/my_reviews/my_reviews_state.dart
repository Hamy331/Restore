import '../../models/my_review_item.dart';
import '../../repositories/my_reviews_repository.dart';

/// Trạng thái danh sách Đánh giá của tôi. Không so sánh theo giá trị: mỗi lần
/// emit đều vẽ lại, như setState.
class MyReviewsState {
  const MyReviewsState({
    required this.status,
    this.items = const [],
    this.page = 0,
    this.loading = false,
    this.failed = false,
    this.hasMore = false,
  });

  final MyReviewStatus status;
  final List<MyReviewItem> items;

  /// Trang cuối đã tải (0: chưa tải trang nào)
  final int page;
  final bool loading, failed, hasMore;

  MyReviewsState copyWith({
    MyReviewStatus? status,
    List<MyReviewItem>? items,
    int? page,
    bool? loading,
    bool? failed,
    bool? hasMore,
  }) => MyReviewsState(
    status: status ?? this.status,
    items: items ?? this.items,
    page: page ?? this.page,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    hasMore: hasMore ?? this.hasMore,
  );
}
