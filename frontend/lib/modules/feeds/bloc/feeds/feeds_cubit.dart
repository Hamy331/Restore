import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/feed_models.dart';
import '../../repositories/feeds_repository.dart';
import '../../services/feed_video_service.dart';
import 'feeds_state.dart';

/// Ảnh / video chọn trong trình soạn bài, chưa tải lên
class FeedAttachment {
  const FeedAttachment.image(this.path) : video = null;
  FeedAttachment.video(XFile this.video) : path = video.path;

  /// Đường dẫn file trên máy (ảnh, hoặc file của [video])
  final String path;
  final XFile? video;

  bool get isVideo => video != null;
}

class FeedsCubit extends Cubit<FeedsState> {
  /// [authorId] khác null: danh sách bài của một người (trang hồ sơ), không
  /// có tab "Đang theo dõi".
  FeedsCubit({
    FeedsRepository? repository,
    this.authorId,
    FeedVideoService? videoService,
  }) : _repository = repository ?? ApiFeedsRepository(),
       _videoService = videoService,
       super(const FeedsState());
  final FeedsRepository _repository;

  Future<FeedPost> post(String id) => _repository.post(id);
  final String? authorId;
  final FeedVideoService? _videoService;

  /// Mã lỗi lần đăng bài gần nhất (FEED_DAILY_LIMIT, VIDEO_TOO_LARGE, VIDEO_TOO_LONG, NETWORK...); null khi thành công
  String? publishError;
  final Set<String> _reached = {};

  Future<void> recordReach(String postId) async {
    if (state.me == null) return;
    final day = DateTime.now()
        .toUtc()
        .add(const Duration(hours: 7))
        .toIso8601String()
        .substring(0, 10);
    final key = '${state.me!.id}:$postId:$day';
    if (!_reached.add(key)) return;
    try {
      await _repository.recordReach(postId);
    } catch (_) {
      _reached.remove(key);
    }
  }

  /// Con trỏ trang tiếp theo của danh sách bài và số thế hệ của lần tải
  /// gần nhất (bỏ kết quả của lần tải cũ khi người dùng đã đổi tab).
  String? _cursor;
  int _generation = 0;

  void _emit(FeedsState next) {
    if (!isClosed) emit(next);
  }

  void _fail() => _emit(state.copyWith(error: FeedError.action));

  /// Đánh dấu [key] đang chạy; trả `false` nếu thao tác đó đã chạy rồi.
  bool _begin(String key) {
    if (state.isPending(key)) return false;
    _emit(state.copyWith(pending: {...state.pending, key}));
    return true;
  }

  void _end(String key) =>
      _emit(state.copyWith(pending: {...state.pending}..remove(key)));

  void _replace(FeedPost post) => _emit(
    state.copyWith(
      posts: [for (final p in state.posts) p.id == post.id ? post : p],
    ),
  );

  FeedPost? find(String id) {
    for (final p in state.posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> loadMe({bool refresh = false}) async {
    if (!refresh && state.me != null) return;
    try {
      final me = await _repository.me();
      _emit(state.copyWith(me: me));
    } catch (_) {
      // Không có hồ sơ thì vẫn hiển thị avatar chữ "Bạn".
    }
  }

  /// Đổi tab thì xoá danh sách cũ để hiện spinner; làm mới cùng tab thì giữ
  /// danh sách đang có cho tới khi dữ liệu mới về.
  Future<void> search(String query) => load(query: query.trim());

  Future<void> load({bool? following, String? query}) async {
    final tab = following ?? state.onlyFollowing, version = ++_generation;
    final searchQuery = query ?? state.searchQuery;
    final keep =
        tab == state.onlyFollowing &&
        searchQuery == state.searchQuery &&
        !state.failed;
    _emit(
      state.copyWith(
        posts: keep ? state.posts : const [],
        onlyFollowing: tab,
        searchQuery: searchQuery,
        loading: true,
        failed: false,
        loadingMore: false,
        loadMoreFailed: false,
      ),
    );
    try {
      final page = await _repository.posts(
        following: tab,
        authorId: authorId,
        query: searchQuery,
      );
      if (isClosed || version != _generation) return;
      _cursor = page.nextCursor;
      _emit(state.copyWith(posts: page.items, loading: false));
    } catch (e) {
      if (isClosed || version != _generation) return;
      _emit(
        keep && state.posts.isNotEmpty
            ? state.copyWith(loading: false, error: FeedError.action)
            : state.copyWith(posts: const [], loading: false, failed: true),
      );
    }
  }

  /// Lỗi thì dừng tự tải thêm khi cuộn; người dùng bấm "Thử lại" để gọi
  /// [loadMore] với `retry: true`.
  Future<void> loadMore({bool retry = false}) async {
    if (_cursor == null || state.loadingMore || state.loading) return;
    if (state.loadMoreFailed && !retry) return;
    final version = _generation;
    _emit(state.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final page = await _repository.posts(
        following: state.onlyFollowing,
        authorId: authorId,
        cursor: _cursor,
        query: state.searchQuery,
      );
      if (isClosed || version != _generation) return;
      _cursor = page.nextCursor;
      final ids = state.posts.map((p) => p.id).toSet();
      _emit(
        state.copyWith(
          posts: [
            ...state.posts,
            ...page.items.where((p) => !ids.contains(p.id)),
          ],
          loadingMore: false,
        ),
      );
    } catch (e) {
      if (isClosed || version != _generation) return;
      _emit(state.copyWith(loadingMore: false, loadMoreFailed: true));
    }
  }

  void select(bool following) {
    if (following == state.onlyFollowing && !state.failed) return;
    load(following: following);
  }

  Future<void> toggleFollow(String authorId) async {
    final key = 'follow:$authorId';
    if (!_begin(key)) return;
    try {
      final value = !state.following.contains(authorId);
      await _repository.follow(authorId, value);
      _emit(
        state.copyWith(
          posts: [
            for (final p in state.posts)
              if (!(state.onlyFollowing && !value && p.authorId == authorId))
                p.authorId == authorId ? p.copyWith(following: value) : p,
          ],
        ),
      );
    } catch (e) {
      _fail();
    } finally {
      _end(key);
    }
  }

  /// Cập nhật giao diện ngay, sau đó đồng bộ theo server; lỗi thì hoàn tác.
  Future<void> toggleLike(FeedPost post) async {
    final key = 'like:${post.id}';
    if (!_begin(key)) return;
    final current = find(post.id) ?? post;
    _replace(
      current.copyWith(
        liked: !current.liked,
        likes: current.likes + (current.liked ? -1 : 1),
      ),
    );
    try {
      final result = await _repository.likePost(post.id, !current.liked);
      final latest = find(post.id);
      if (latest != null) {
        _replace(latest.copyWith(liked: result.liked, likes: result.likes));
      }
    } catch (e) {
      final latest = find(post.id);
      if (latest != null) {
        _replace(latest.copyWith(liked: current.liked, likes: current.likes));
      }
      _fail();
    } finally {
      _end(key);
    }
  }

  void _replaceComment(String postId, FeedComment comment) => _emit(
    state.copyWith(
      comments: {
        ...state.comments,
        postId: [
          for (final c in state.comments[postId] ?? const <FeedComment>[])
            c.id == comment.id ? comment : c,
        ],
      },
    ),
  );

  Future<void> toggleCommentLike(String postId, FeedComment comment) async {
    final key = 'like:${comment.id}';
    if (!_begin(key)) return;
    _replaceComment(
      postId,
      comment.copyWith(
        liked: !comment.liked,
        likes: comment.likes + (comment.liked ? -1 : 1),
      ),
    );
    try {
      final result = await _repository.likeComment(comment.id, !comment.liked);
      _replaceComment(
        postId,
        comment.copyWith(liked: result.liked, likes: result.likes),
      );
    } catch (e) {
      _replaceComment(postId, comment);
      _fail();
    } finally {
      _end(key);
    }
  }

  Future<void> loadComments(String id, {bool more = false}) async {
    final key = 'comments:$id';
    if (!_begin(key)) return;
    try {
      final page = await _repository.comments(
        id,
        cursor: more ? state.commentCursors[id] : null,
      );
      final merged = {
        for (final c in [if (more) ...?state.comments[id], ...page.items])
          c.id: c,
      };
      _emit(
        state.copyWith(
          comments: {...state.comments, id: merged.values.toList()},
          commentCursors: {...state.commentCursors, id: page.nextCursor},
        ),
      );
    } catch (e) {
      _fail();
    } finally {
      _end(key);
    }
  }

  Future<bool> comment(
    FeedPost post,
    String text, {
    String? image,
    String? parentId,
  }) async {
    final key = 'send:${post.id}';
    if ((text.trim().isEmpty && image == null) ||
        text.length > 2000 ||
        !_begin(key)) {
      return false;
    }
    try {
      final imageUrl = image == null ? null : await _repository.upload(image);
      final created = await _repository.comment(
        post.id,
        text.trim(),
        imageUrl: imageUrl,
        parentId: parentId,
      );
      final latest = find(post.id) ?? post;
      _emit(
        state.copyWith(
          posts: [
            for (final p in state.posts)
              p.id == post.id
                  ? latest.copyWith(commentCount: latest.commentCount + 1)
                  : p,
          ],
          comments: {
            ...state.comments,
            post.id: [...?state.comments[post.id], created],
          },
        ),
      );
      return true;
    } catch (e) {
      _fail();
      return false;
    } finally {
      _end(key);
    }
  }

  Future<bool> delete(FeedPost post) async {
    final key = 'delete:${post.id}';
    if (!post.isMine || !_begin(key)) return false;
    try {
      await _repository.delete(post.id);
      _emit(
        state.copyWith(
          posts: state.posts.where((p) => p.id != post.id).toList(),
        ),
      );
      return true;
    } catch (e) {
      _fail();
      return false;
    } finally {
      _end(key);
    }
  }

  Future<bool> report(FeedPost post, String reason) async {
    final key = 'report:${post.id}';
    if (post.isMine || !_begin(key)) return false;
    try {
      await _repository.report(post, reason);
      return true;
    } catch (e) {
      _fail();
      return false;
    } finally {
      _end(key);
    }
  }

  /// Lỗi đăng bài không phát qua [FeedsState.error]; composer đọc [publishError] để báo lỗi.
  /// Bài có chữ và / hoặc tối đa [FeedPost.maxMedia] ảnh / video, tải lên cùng
  /// lúc (tối đa [_uploadsAtOnce] file) rồi đăng một lần, giữ thứ tự đã chọn.
  Future<bool> publish(
    String text, {
    List<FeedAttachment> attachments = const [],
  }) async {
    const key = 'publish';
    publishError = null;
    if ((text.trim().isEmpty && attachments.isEmpty) ||
        attachments.length > FeedPost.maxMedia ||
        text.length > 2000 ||
        !_begin(key)) {
      return false;
    }
    try {
      // Kiểm tra lại trước khi tải ảnh / video vì phiên đăng nhập có thể vừa hết.
      final me = await _repository.me();
      _emit(state.copyWith(me: me));
      if (!me.canPost) return false;
      final videos = _videoService ?? FeedVideoService();
      final media = await _inParallel(attachments, (item) async {
        if (item.video case final video?) {
          return FeedMedia.video(await videos.upload(video));
        }
        return FeedMedia.image(await _repository.upload(item.path));
      });
      final post = await _repository.publish(text.trim(), media: media);
      // Bài của mình không thuộc tab "Đang theo dõi" nên chỉ chèn vào
      // "Dành cho bạn" hoặc trang hồ sơ của chính mình.
      if (!state.onlyFollowing &&
          post.text.toLowerCase().contains(state.searchQuery.toLowerCase()) &&
          (authorId == null || authorId == post.authorId)) {
        _emit(state.copyWith(posts: [post, ...state.posts]));
      }
      return true;
    } on FeedVideoException catch (e) {
      publishError = e.code;
      return false;
    } on DioException catch (e) {
      final data = e.response?.data;
      publishError = data is Map && data['code'] is String
          ? data['code'] as String
          : e.response == null
          ? 'NETWORK'
          : null;
      return false;
    } catch (e) {
      return false;
    } finally {
      _end(key);
    }
  }
}

/// Số ảnh / video tải lên cùng lúc khi đăng bài: nhanh hơn tải lần lượt mà
/// không giữ quá nhiều video trong bộ nhớ một lúc
const _uploadsAtOnce = 3;

/// Chạy [task] cho từng phần tử, tối đa [_uploadsAtOnce] việc cùng lúc; kết quả
/// đúng thứ tự [items]. Một việc lỗi thì không bắt đầu việc mới và báo lỗi đó.
Future<List<R>> _inParallel<T, R>(
  List<T> items,
  Future<R> Function(T) task,
) async {
  final results = List<R?>.filled(items.length, null);
  var next = 0;
  var failed = false;
  Future<void> worker() async {
    while (!failed && next < items.length) {
      final index = next++;
      try {
        results[index] = await task(items[index]);
      } catch (_) {
        failed = true;
        rethrow;
      }
    }
  }

  await Future.wait([
    for (var i = 0; i < _uploadsAtOnce && i < items.length; i++) worker(),
  ], eagerError: true);
  return results.cast<R>();
}
