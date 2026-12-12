// Dữ liệu giả cho test: tách từ lib/features/listings/repositories/posting_quota_repository.dart
import 'mock_posting_quota_store.dart';
import 'package:restore/features/listings/models/posting_quota.dart';
import 'package:restore/features/listings/repositories/posting_quota_repository.dart';

/// Đọc dữ liệu mẫu (cùng cấu trúc JSON với API)
class MockPostingQuotaRepository implements PostingQuotaRepository {
  MockPostingQuotaRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<PostingQuota> getQuota() async {
    await Future<void>.delayed(latency);
    return MockPostingQuotaStore.quota();
  }
}
