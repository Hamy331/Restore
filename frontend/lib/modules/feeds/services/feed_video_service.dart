import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';
import 'video_local_controller.dart'
    if (dart.library.io) 'video_local_controller_io.dart';

class ListingVideoException implements Exception {
  const ListingVideoException(this.code);
  final String code;
}

/// App kiểm tra sớm để tránh tải file quá lớn; backend đọc lại file độc lập.
class ListingVideoService {
  ListingVideoService({
    Dio? dio,
    ImagePicker? picker,
    Future<Duration> Function(XFile)? duration,
  }) : _dio = dio ?? ApiClient().dio,
       _picker = picker ?? ImagePicker(),
       _duration = duration ?? _readDuration;
  static const maxBytes = 100 * 1024 * 1024;
  static const maxDuration = Duration(seconds: 60);
  final Dio _dio;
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

  Future<bool> canAttach() async {
    if (AppEnvironment.useMockData) return true;
    final data = (await _dio.get('/users/me')).data['data'];
    return data['professional']?['active'] == true;
  }

  Future<XFile?> pick() =>
      _picker.pickVideo(source: ImageSource.gallery, maxDuration: maxDuration);

  Future<String> upload(
    XFile file, {
    CancelToken? cancelToken,
    ProgressCallback? onProgress,
  }) async {
    if (await file.length() > maxBytes) {
      throw const ListingVideoException('VIDEO_TOO_LARGE');
    }
    final duration = await _duration(file);
    if (duration <= Duration.zero || duration > maxDuration) {
      throw const ListingVideoException('VIDEO_TOO_LONG');
    }
    final bytes = await file.readAsBytes();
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
}
