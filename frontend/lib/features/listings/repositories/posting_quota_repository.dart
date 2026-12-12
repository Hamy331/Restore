import 'package:restore/core/network/api_client.dart';
import '../models/posting_quota.dart';

/// Hạn mức đăng tin của người dùng hiện tại
abstract class PostingQuotaRepository {
  Future<PostingQuota> getQuota();
}
/// Gọi `GET /listings/posting-quota`. Không giữ cache vì lượt thay đổi sau khi
/// gửi đăng, bị từ chối hoặc bắt đầu kỳ cấp lượt mới.
class ApiPostingQuotaRepository implements PostingQuotaRepository {
  ApiPostingQuotaRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<PostingQuota> getQuota() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>(
      '/listings/posting-quota',
    );
    final data = response.data?['data'];
    if (data is! Map) throw const FormatException('Missing response data');
    return PostingQuota.fromJson(Map<String, dynamic>.from(data));
  }
}
