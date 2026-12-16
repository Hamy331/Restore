import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/data/models/enums/user_role.dart';
import 'package:restore/data/models/user_model.dart';

/// Tính năng AI dùng được không (`GET /ai/features`, máy chủ đọc từ cấu hình .env)
class AiFeatureFlags extends Equatable {
  const AiFeatureFlags({this.compose = true, this.assistant = true});

  factory AiFeatureFlags.fromJson(Map<String, dynamic> json) => AiFeatureFlags(
    compose: json['compose'] != false,
    assistant: json['assistant'] != false,
  );

  /// AI soạn tin (nút "Soạn bằng AI" ở bước đăng tin)
  final bool compose;

  /// Trợ lý RoundStore AI (bong bóng, cửa sổ chat)
  final bool assistant;

  AiFeatureFlags copyWith({bool? compose, bool? assistant}) => AiFeatureFlags(
    compose: compose ?? this.compose,
    assistant: assistant ?? this.assistant,
  );

  @override
  List<Object?> get props => [compose, assistant];
}

/// Máy chủ đã bật AI chưa, dùng chung cả app (như SellerSession): chưa bật thì
/// ẩn nút "Soạn bằng AI" và bong bóng trợ lý.
///
/// Mặc định coi như bật để không nháy ẩn / hiện lúc mở app; máy chủ vẫn trả
/// 503 `AI_NOT_CONFIGURED` nếu AI chưa bật.
class AiFeatures {
  AiFeatures._();

  static final ValueNotifier<AiFeatureFlags> flags = ValueNotifier(
    const AiFeatureFlags(),
  );

  /// Có hiện lối vào trợ lý AI (bong bóng, cửa sổ chat) cho [user] không:
  /// máy chủ đã bật AI và không phải ADMIN (ADMIN không có quyền
  /// `ai:assistant-use`, gọi vào sẽ nhận 403). Khách vẫn thấy, bấm vào thì
  /// được mời đăng nhập.
  static bool assistantVisibleFor(UserModel? user) =>
      flags.value.assistant && user?.role != UserRole.admin;

  /// Dio giả cho test (mặc định gọi API thật qua ApiClient)
  @visibleForTesting
  static Dio? testDio;

  /// Tải lại trạng thái (mở app, app quay lại foreground). Lỗi thì giữ nguyên.
  static Future<void> refresh() async {
    final dio = testDio;
    try {
      final response = await (dio ?? ApiClient().dio).get<Map<String, dynamic>>(
        '/ai/features',
      );
      final data = response.data?['data'];
      if (data is Map) {
        flags.value = AiFeatureFlags.fromJson(Map<String, dynamic>.from(data));
      }
    } catch (_) {
      // Mất mạng / máy chủ lỗi: giữ trạng thái đang có
    }
  }
}
