import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../core/network/api_client.dart';

/// Mục đích ảnh; backend lưu mỗi loại vào một khu riêng (feeds, avatars, posters).
/// verification: giấy phép kinh doanh trong hồ sơ Đối tác, khu riêng chỉ người gửi và admin xem được
/// support: ảnh đính kèm yêu cầu hỗ trợ, khu riêng như verification
enum ImagePurpose { feed, avatar, cover, poster, verification, support }

/// Tải ảnh cục bộ lên `POST /media/images`, trả về đường dẫn `/api/v1/media/...`.
/// Lưu nguyên đường dẫn này lên server; khi hiển thị thì `resolveMediaUrl`
/// ghép thêm origin của API.
class ImageUploadService {
  ImageUploadService({Dio? dio}) : _dio = dio ?? ApiClient().dio;
  final Dio _dio;

  static const maxBytes = 5 * 1024 * 1024;

  Future<String> upload(
    String path, {
    ImagePurpose purpose = ImagePurpose.feed,
  }) async {
    final bytes = await XFile(path).readAsBytes();
    return uploadBytes(bytes, purpose: purpose);
  }

  /// Tải ảnh đã có sẵn trong bộ nhớ (VD poster vừa cắt)
  Future<String> uploadBytes(
    List<int> bytes, {
    ImagePurpose purpose = ImagePurpose.feed,
  }) async {
    if (bytes.length > maxBytes) throw const ImageTooLargeException();
    final response = await _dio.post(
      '/media/images',
      queryParameters: {'purpose': purpose.name},
      data: Stream.value(bytes),
      options: Options(
        contentType: contentType(bytes),
        headers: {'Content-Length': bytes.length},
      ),
    );
    return response.data['data']['imageUrl'];
  }

  /// Nhận dạng theo magic bytes; picker đã nén nên mặc định là JPEG.
  static String contentType(List<int> bytes) {
    if (bytes.length > 8 && bytes[0] == 0x89 && bytes[1] == 0x50) {
      return 'image/png';
    }
    if (bytes.length > 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }
    return 'image/jpeg';
  }
}

class ImageTooLargeException implements Exception {
  const ImageTooLargeException();
}
