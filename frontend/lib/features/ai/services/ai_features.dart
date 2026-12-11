import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:restore/core/config/app_environment.dart';
import 'package:restore/core/network/api_client.dart';

/// Tính năng AI admin đang bật (`GET /ai/features`)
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

/// Công tắc AI do admin bật / tắt, dùng chung cả app (như SellerSession).
///
/// Mặc định coi như bật để không nháy ẩn / hiện lúc mở app; máy chủ vẫn chặn
/// khi tính năng tắt (503 `AI_DISABLED`), khi đó gọi [markDisabled] để ẩn ngay.
class AiFeatures {
  AiFeatures._();

  static final ValueNotifier<AiFeatureFlags> flags = ValueNotifier(
    const AiFeatureFlags(),
  );

  /// Mã lỗi máy chủ trả khi admin đã tắt tính năng
  static const String disabledCode = 'AI_DISABLED';

  /// Dio giả cho test (mặc định gọi API thật qua ApiClient)
  @visibleForTesting
  static Dio? testDio;

  /// Tải lại công tắc (mở app, app quay lại foreground). Lỗi thì giữ nguyên.
  static Future<void> refresh() async {
    final dio = testDio;
    if (AppEnvironment.useMockData && dio == null) return;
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

  /// Máy chủ báo tính năng đã tắt giữa chừng: ẩn ngay rồi tải lại cho chắc
  static void markDisabled({bool compose = false, bool assistant = false}) {
    flags.value = flags.value.copyWith(
      compose: compose ? false : null,
      assistant: assistant ? false : null,
    );
    refresh();
  }
}
