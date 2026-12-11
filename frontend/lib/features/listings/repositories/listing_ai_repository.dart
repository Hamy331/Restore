import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/network/api_client.dart';
import 'listings_repository.dart'
    show ApiListingsRepository, ListingImageException, ListingImageProblem;

/// Nguồn của một thông tin AI điền: thấy trong ảnh hay người bán đã kể
enum AiAttributeSource { photo, note }

/// Một thông tin chi tiết AI gợi ý: [value] là giá trị lưu của thuộc tính
/// (với trường chọn là option value)
class AiAttributeValue {
  const AiAttributeValue(this.value, this.from);

  final String value;
  final AiAttributeSource from;
}

/// Gợi ý AI soạn từ ảnh và lời kể của người bán. Chỉ là gợi ý, người bán xem
/// lại rồi mới dùng.
///
/// - [categoryMatch] false: ảnh không giống món thuộc danh mục đã chọn, không
///   có gợi ý nào.
/// - [prohibited]: AI nghi món là hàng cấm giao dịch ([reason] nói vì sao),
///   không có gợi ý nào.
/// - [noteIgnored]: lời kể bị bỏ qua (có câu ra lệnh cho AI), AI chỉ xem ảnh.
class ListingAiSuggestion {
  const ListingAiSuggestion({
    required this.composeId,
    this.categoryMatch = true,
    this.title = '',
    this.description = '',
    this.attributes = const {},
    this.prohibited = false,
    this.reason = '',
    this.noteIgnored = false,
  });

  factory ListingAiSuggestion.fromJson(Map<String, dynamic> json) {
    final attributes = <String, AiAttributeValue>{};
    final raw = json['attributes'];
    if (raw is Map) {
      for (final MapEntry(:key, :value) in raw.entries) {
        if (value is! Map || value['value'] is! String) continue;
        final text = (value['value'] as String).trim();
        if (text.isEmpty) continue;
        attributes['$key'] = AiAttributeValue(
          text,
          value['from'] == 'note'
              ? AiAttributeSource.note
              : AiAttributeSource.photo,
        );
      }
    }
    return ListingAiSuggestion(
      composeId: '${json['composeId'] ?? ''}',
      categoryMatch: json['categoryMatch'] != false,
      title: '${json['title'] ?? ''}'.trim(),
      description: '${json['description'] ?? ''}'.trim(),
      attributes: attributes,
      prohibited: json['prohibited'] == true,
      reason: '${json['reason'] ?? ''}'.trim(),
      noteIgnored: json['noteIgnored'] == true,
    );
  }

  final String composeId;
  final bool categoryMatch;
  final String title;
  final String description;
  final Map<String, AiAttributeValue> attributes;
  final bool prohibited;
  final String reason;
  final bool noteIgnored;

  /// Có gì để điền vào form không
  bool get hasContent =>
      !prohibited &&
      categoryMatch &&
      (title.isNotEmpty || description.isNotEmpty || attributes.isNotEmpty);
}

/// AI không soạn được. [code]: mã lỗi API (VD `AI_NOT_CONFIGURED`,
/// `AI_DISABLED`, `RATE_LIMITED`), [message]: câu báo của máy chủ nếu có.
class ListingAiException implements Exception {
  const ListingAiException({this.code, this.message});

  final String? code;
  final String? message;
}

/// AI soạn tin (`POST /listings/ai/compose`): gửi tối đa 3 ảnh đầu, lời kể và
/// danh mục đã chọn; nhận gợi ý tiêu đề, mô tả, thông tin chi tiết và cảnh báo
/// hàng cấm. Máy chủ không lưu tin.
class ListingAiRepository {
  ListingAiRepository({Dio? dio, Future<Uint8List> Function(String)? readImage})
    : _dio = dio ?? ApiClient().dio,
      _readImage = readImage ?? ((path) => XFile(path).readAsBytes());

  final Dio _dio;
  final Future<Uint8List> Function(String) _readImage;

  static const Duration _timeout = Duration(seconds: 60);

  /// Số ảnh đầu gửi cho AI
  static const int maxImages = 3;

  /// Lời kể dài tối đa (máy chủ cũng cắt)
  static const int maxNoteLength = 300;

  static const int _maxImageBytes = 5 * 1024 * 1024;

  /// Tổng dung lượng ảnh gửi đi: vượt thì bỏ các ảnh sau (luôn giữ ảnh đầu)
  static const int _maxTotalBytes = 8 * 1024 * 1024;

  Future<ListingAiSuggestion> compose({
    required List<String> images,
    required String categoryId,
    String subcategoryId = '',
    String note = '',
  }) async {
    final encoded = <Map<String, String>>[];
    var total = 0;
    for (final image in images.take(maxImages)) {
      final bytes = await _bytes(image);
      if (bytes.isEmpty || bytes.length > _maxImageBytes) {
        // Ảnh bìa hỏng / quá lớn thì báo; ảnh sau chỉ bỏ qua
        if (encoded.isEmpty) {
          throw const ListingImageException(ListingImageProblem.tooLarge);
        }
        continue;
      }
      if (encoded.isNotEmpty && total + bytes.length > _maxTotalBytes) break;
      total += bytes.length;
      encoded.add({
        'mimeType': ApiListingsRepository.imageContentType(bytes),
        'data': base64Encode(bytes),
      });
    }
    if (encoded.isEmpty) {
      throw const ListingImageException(ListingImageProblem.tooLarge);
    }
    final text = note.trim();
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/listings/ai/compose',
        data: {
          'images': encoded,
          'categoryId': categoryId,
          if (subcategoryId.isNotEmpty) 'subcategoryId': subcategoryId,
          // Ô nhập đã giới hạn maxNoteLength; máy chủ cắt thêm nếu dài hơn
          if (text.isNotEmpty) 'note': text,
        },
        options: Options(sendTimeout: _timeout, receiveTimeout: _timeout),
      );
      final data = response.data?['data'];
      if (data is! Map) throw const ListingAiException();
      return ListingAiSuggestion.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (error) {
      final data = error.response?.data;
      throw ListingAiException(
        code: data is Map ? '${data['code']}' : null,
        message: data is Map && data['error'] is String
            ? data['error'] as String
            : null,
      );
    }
  }

  /// Báo máy chủ người bán đã dùng gợi ý (để đo tỉ lệ gợi ý được dùng).
  /// Lỗi thì bỏ qua: không ảnh hưởng việc soạn tin.
  Future<void> markApplied(String composeId) async {
    if (composeId.isEmpty) return;
    try {
      await _dio.post<void>('/listings/ai/compose/$composeId/applied');
    } on Exception {
      // bỏ qua
    }
  }

  /// Ảnh trên máy đọc thẳng; ảnh đã tải lên (tin nháp, tin đang sửa) lấy bản
  /// thu nhỏ 960px cho nhẹ
  Future<Uint8List> _bytes(String image) async {
    final uri = Uri.tryParse(image);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      final response = await _dio.get<List<int>>(
        image,
        queryParameters: {'w': 960},
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    }
    return _readImage(image);
  }
}
