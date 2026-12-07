import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/network/api_client.dart';
import 'video_local_controller.dart'
    if (dart.library.io) 'video_local_controller_io.dart';

class FeedVideoException implements Exception {
  const FeedVideoException(this.code);
  final String code;
}

/// Video bài Bảng tin (mọi tài khoản đăng bài được): app kiểm tra sớm để tránh tải file quá lớn;
/// backend kiểm tra lại độc lập.
///
/// Máy chủ lưu trên CDN thì app gửi video thẳng lên CDN (video chỉ đi một chặng, đăng nhanh hơn):
/// xin giấy phép ở máy chủ → gửi file lên CDN → báo máy chủ kiểm tra. Máy chủ không hỗ trợ (lưu trên
/// đĩa, máy dev) thì gửi file qua máy chủ như cũ.
class FeedVideoService {
  FeedVideoService({
    Dio? dio,
    Dio? cdnDio,
    ImagePicker? picker,
    Future<Duration> Function(XFile)? duration,
  }) : _dio = dio ?? ApiClient().dio,
       _cdnDio = cdnDio ?? Dio(),
       _picker = picker ?? ImagePicker(),
       _duration = duration ?? _readDuration;
  static const maxBytes = 100 * 1024 * 1024;
  static const maxDuration = Duration(seconds: 60);
  final Dio _dio;

  /// Gửi file lên CDN: Dio riêng, không kèm token đăng nhập của máy chủ
  final Dio _cdnDio;
  final ImagePicker _picker;
  final Future<Duration> Function(XFile) _duration;

  static Future<Duration> _readDuration(XFile file) async {
    final controller = localVideoController(file.path);
    try {
      await controller.initialize();
      return controller.value.duration;
    } finally {
      await controller.dispose();
    }
  }

  Future<XFile?> pick() =>
      _picker.pickVideo(source: ImageSource.gallery, maxDuration: maxDuration);

  Future<String> upload(
    XFile file, {
    CancelToken? cancelToken,
    ProgressCallback? onProgress,
  }) async {
    if (await file.length() > maxBytes) {
      throw const FeedVideoException('VIDEO_TOO_LARGE');
    }
    final duration = await _duration(file);
    if (duration <= Duration.zero || duration > maxDuration) {
      throw const FeedVideoException('VIDEO_TOO_LONG');
    }
    final bytes = await file.readAsBytes();
    final ticket = await _ticket(file, cancelToken);
    if (ticket != null) {
      return _uploadDirect(ticket, file, bytes, cancelToken, onProgress);
    }
    final response = await _dio.post(
      '/media/videos',
      data: bytes,
      cancelToken: cancelToken,
      onSendProgress: onProgress,
      options: Options(
        contentType: 'application/octet-stream',
        sendTimeout: const Duration(minutes: 10),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );
    return response.data['data']['videoUrl'] as String;
  }

  /// Đuôi file gửi máy chủ: theo tên file, không có thì theo kiểu file (máy chủ sửa lại theo định dạng thật)
  static String _extension(XFile file) {
    final name = (file.name.isNotEmpty ? file.name : file.path).toLowerCase();
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot + 1);
    if (const {'mp4', 'mov', 'webm'}.contains(ext)) return ext;
    return switch (file.mimeType) {
      'video/quicktime' => 'mov',
      'video/webm' => 'webm',
      _ => 'mp4',
    };
  }

  /// Giấy phép gửi thẳng lên CDN; null khi máy chủ không hỗ trợ (gửi qua máy chủ)
  Future<Map<String, dynamic>?> _ticket(
    XFile file,
    CancelToken? cancelToken,
  ) async {
    try {
      final response = await _dio.post(
        '/media/videos/direct',
        data: {'extension': _extension(file)},
        cancelToken: cancelToken,
      );
      return Map<String, dynamic>.from(response.data['data'] as Map);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 409 &&
          data is Map &&
          data['code'] == 'DIRECT_UPLOAD_UNAVAILABLE') {
        return null;
      }
      rethrow;
    }
  }

  Future<String> _uploadDirect(
    Map<String, dynamic> ticket,
    XFile file,
    List<int> bytes,
    CancelToken? cancelToken,
    ProgressCallback? onProgress,
  ) async {
    final fields = Map<String, dynamic>.from(ticket['fields'] as Map);
    try {
      await _cdnDio.post(
        ticket['uploadUrl'] as String,
        data: FormData.fromMap({
          ...fields,
          'file': MultipartFile.fromBytes(
            bytes,
            filename: 'video.${_extension(file)}',
          ),
        }),
        cancelToken: cancelToken,
        onSendProgress: onProgress,
        options: Options(
          sendTimeout: const Duration(minutes: 10),
          receiveTimeout: const Duration(minutes: 2),
        ),
      );
    } on DioException catch (e) {
      // Không tới được CDN: để bên gọi báo lỗi mạng; CDN từ chối file thì báo theo lý do
      if (e.response == null) rethrow;
      final error = e.response?.data;
      final message = error is Map && error['error'] is Map
          ? '${(error['error'] as Map)['message']}'.toLowerCase()
          : '';
      throw FeedVideoException(
        message.contains('too large') ? 'VIDEO_TOO_LARGE' : 'INVALID_VIDEO',
      );
    }
    final confirmed = await _dio.post(
      '/media/videos/direct/confirm',
      data: {'videoUrl': ticket['videoUrl']},
      cancelToken: cancelToken,
    );
    return confirmed.data['data']['videoUrl'] as String;
  }
}
