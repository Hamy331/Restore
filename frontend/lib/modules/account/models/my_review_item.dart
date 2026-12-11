/// Một giao dịch trong trang Đánh giá của tôi / Lịch sử giao dịch
/// (`GET /users/me/reviews`), kèm đánh giá mình đã gửi nếu có.
class MyReviewItem {
  const MyReviewItem({
    required this.conversationId,
    required this.title,
    required this.price,
    required this.image,
    required this.recipientName,
    required this.isSeller,
    required this.date,
    required this.review,
    this.deadline,
    this.closed = false,
    this.otherReviewed = false,
  });

  factory MyReviewItem.fromJson(Map<String, dynamic> json) {
    final review = json['review'] as Map<String, dynamic>?;
    return MyReviewItem(
      conversationId: json['conversationId'] as String,
      title: json['title'] as String,
      price: num.tryParse(json['price'].toString()),
      image: json['image'] as String?,
      recipientName: json['recipientName'] as String?,
      isSeller: json['isSeller'] == true,
      date: DateTime.tryParse(
        (review?['createdAt'] ?? json['acceptedAt']).toString(),
      )?.toLocal(),
      deadline: DateTime.tryParse('${json['deadline']}')?.toLocal(),
      closed: json['closed'] == true,
      otherReviewed: json['otherReviewed'] == true,
      review: review == null
          ? null
          : (
              stars: (review['stars'] as num).toDouble(),
              comment: review['comment'] as String,
              tags: (review['tags'] as List).cast<String>(),
              published: review['publishedAt'] != null,
              removed: review['removed'] == true,
            ),
    );
  }

  final String conversationId, title;
  final num? price;
  final String? image, recipientName;
  final bool isSeller;
  final DateTime? date;

  /// Hạn gửi / sửa đánh giá
  final DateTime? deadline;

  /// Đã công khai hoặc hết hạn
  final bool closed;

  /// Bên kia đã đánh giá mình (chưa thấy nội dung)
  final bool otherReviewed;
  final ({
    double stars,
    String comment,
    List<String> tags,
    bool published,
    bool removed,
  })?
  review;

  /// Đã gửi, chưa công khai và còn hạn: được sửa
  bool get editable => review != null && !review!.published && !closed;
}
