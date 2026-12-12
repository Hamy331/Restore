// Dữ liệu giả cho test: tách từ lib/shared/repositories/listing_filter_options_repository.dart
import 'listing_filter_mock_data.dart';
import 'package:restore/shared/models/listing_filter_options.dart';
import 'package:restore/shared/repositories/listing_filter_options_repository.dart';

/// Đọc dữ liệu mẫu, có độ trễ giả lập để sheet xử lý trạng thái tải
class MockListingFilterOptionsRepository
    implements ListingFilterOptionsRepository {
  MockListingFilterOptionsRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<ListingFilterOptions> getOptions() async {
    await Future<void>.delayed(latency);
    return ListingFilterOptions.fromJson(ListingFilterMockData.options);
  }
}
