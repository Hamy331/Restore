import '../../../core/network/media_url.dart';
import 'package:equatable/equatable.dart';

class FeedUser extends Equatable {
  const FeedUser({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.canPost = false,
    this.isProfessional = false,
    this.isPartner = false,
    this.isAdmin = false,
    this.feedDailyLimit,
  });
  FeedUser.fromJson(Map<String, dynamic> j)
    : id = '${j['id'] ?? ''}',
      name = j['fullName'] as String? ?? '',
      avatarUrl = resolveMediaUrl(j['avatarUrl'] as String?),
      canPost = j['canPost'] == true,
      isProfessional = j['isProfessional'] == true,
      isPartner = j['isPartner'] == true,
      isAdmin = j['isAdmin'] == true,
      feedDailyLimit = (j['feedDailyLimit'] as num?)?.toInt();
  final String id, name;
  final String? avatarUrl;

  final bool isProfessional, isPartner;

  /// Tác giả là admin RoundStore (nhãn "Admin RoundStore" trên bài)
  final bool isAdmin;

  /// Mọi tài khoản đã đăng nhập đăng được bài (ảnh hoặc video)
  final bool canPost;

  /// Số bài được đăng mỗi ngày: Cá nhân 1, Professional / Đối tác 3; null = không giới hạn (admin)
  final int? feedDailyLimit;

  @override
  List<Object?> get props => [
    id,
    name,
    avatarUrl,
    canPost,
    isProfessional,
    isPartner,
    isAdmin,
    feedDailyLimit,
  ];
}

class FeedComment extends Equatable {
  const FeedComment({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
    this.image,
    this.parentId,
    this.likes = 0,
    this.liked = false,
  });
  FeedComment.fromJson(Map<String, dynamic> j)
    : id = j['id'],
      author = FeedUser.fromJson(Map<String, dynamic>.from(j['author'])),
      text = j['text'] ?? '',
      image = resolveMediaUrl(j['imageUrl'] as String?),
      parentId = j['parentId'] as String?,
      createdAt = DateTime.parse('${j['createdAt']}'),
      likes = (j['likeCount'] as num?)?.toInt() ?? 0,
      liked = j['likedByMe'] == true;
  final String id, text;
  final String? image, parentId;
  final FeedUser author;
  final DateTime createdAt;
  final int likes;
  final bool liked;

  FeedComment copyWith({int? likes, bool? liked}) => FeedComment(
    id: id,
    author: author,
    text: text,
    createdAt: createdAt,
    image: image,
    parentId: parentId,
    likes: likes ?? this.likes,
    liked: liked ?? this.liked,
  );

  @override
  List<Object?> get props => [
    id,
    author,
    text,
    createdAt,
    likes,
    liked,
    image,
    parentId,
  ];
}

enum FeedMediaType { image, video }

/// Một ảnh / video của bài viết. Ảnh: [url] đã ghép địa chỉ máy chủ để hiện
/// ngay; video: đường dẫn API, trình phát tự ghép.
class FeedMedia extends Equatable {
  const FeedMedia.image(this.url) : type = FeedMediaType.image, poster = null;
  const FeedMedia.video(this.url, {this.poster}) : type = FeedMediaType.video;
  final FeedMediaType type;
  final String url;

  /// Ảnh bìa của video (khung hình đầu, máy chủ tạo khi lưu trên CDN; đã ghép
  /// máy chủ). null thì trình phát tự lấy khung hình đầu từ video.
  final String? poster;

  bool get isVideo => type == FeedMediaType.video;

  /// Đọc { type: IMAGE | VIDEO, url, posterUrl? } từ API; kiểu lạ thì bỏ qua
  static FeedMedia? fromJson(Object? json) {
    if (json is! Map || json['url'] is! String) return null;
    final url = json['url'] as String;
    return switch (json['type']) {
      'IMAGE' => FeedMedia.image(resolveMediaUrl(url) ?? url),
      'VIDEO' => FeedMedia.video(
        url,
        poster: resolveMediaUrl(json['posterUrl'] as String?),
      ),
      _ => null,
    };
  }

  /// Body gửi lên khi đăng bài ([url] là đường dẫn vừa tải lên, chưa ghép máy
  /// chủ). Không gửi ảnh bìa: máy chủ từ chối trường lạ.
  Map<String, String> toJson() => {
    'type': isVideo ? 'VIDEO' : 'IMAGE',
    'url': url,
  };

  @override
  List<Object?> get props => [type, url, poster];
}

/// media của bài; máy chủ cũ chỉ trả imageUrl / videoUrl thì dựng từ đó
List<FeedMedia> _postMedia(Map<String, dynamic> j) {
  if (j['media'] is List) {
    return [for (final item in j['media'] as List) ?FeedMedia.fromJson(item)];
  }
  final image = resolveMediaUrl(j['imageUrl'] as String?);
  final video = j['videoUrl'] as String?;
  return [
    ?(image == null ? null : FeedMedia.image(image)),
    ?(video == null ? null : FeedMedia.video(video)),
  ];
}

class FeedPost extends Equatable {
  const FeedPost({
    required this.id,
    required this.author,
    required this.text,
    required this.createdAt,
    this.media = const [],
    this.isMine = false,
    this.likes = 0,
    this.liked = false,
    this.following = false,
    this.commentCount = 0,
  });
  FeedPost.fromJson(Map<String, dynamic> j)
    : id = j['id'],
      author = FeedUser.fromJson(Map<String, dynamic>.from(j['author'])),
      text = j['text'] ?? '',
      createdAt = DateTime.parse('${j['createdAt']}'),
      media = _postMedia(j),
      likes = (j['likeCount'] as num?)?.toInt() ?? 0,
      liked = j['likedByMe'] == true,
      isMine = j['isMine'] == true,
      following = j['isFollowingAuthor'] == true,
      commentCount = (j['commentCount'] as num?)?.toInt() ?? 0;
  final String id, text;
  final FeedUser author;
  final DateTime createdAt;

  /// Ảnh / video của bài theo thứ tự hiển thị (tối đa [maxMedia])
  final List<FeedMedia> media;
  final bool isMine, liked, following;

  /// Số ảnh / video tối đa của một bài (giống backend)
  static const maxMedia = 10;

  /// Ảnh đầu tiên (VD nội dung báo cáo bài chỉ có ảnh)
  String? get image => media.where((item) => !item.isVideo).firstOrNull?.url;
  final int likes, commentCount;

  String get authorId => author.id;

  FeedPost copyWith({
    int? likes,
    bool? liked,
    bool? following,
    int? commentCount,
  }) => FeedPost(
    id: id,
    author: author,
    text: text,
    createdAt: createdAt,
    media: media,
    isMine: isMine,
    likes: likes ?? this.likes,
    liked: liked ?? this.liked,
    following: following ?? this.following,
    commentCount: commentCount ?? this.commentCount,
  );

  @override
  List<Object?> get props => [
    id,
    author,
    text,
    createdAt,
    media,
    isMine,
    likes,
    liked,
    following,
    commentCount,
  ];
}

/// Một trang kết quả phân trang bằng con trỏ.
class FeedPage<T> {
  const FeedPage(this.items, this.nextCursor);
  final List<T> items;
  final String? nextCursor;
}
