// Dữ liệu giả cho test: tách từ lib/features/listings/repositories/category_repository.dart
import 'package:restore/data/models/category_model.dart';
import 'listing_mock_data.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';

/// Đọc dữ liệu mẫu (cùng cấu trúc JSON với API)
class MockCategoryRepository implements CategoryRepository {
  MockCategoryRepository({this.latency = const Duration(milliseconds: 400)});

  final Duration latency;

  @override
  Future<List<CategoryModel>> getCategories() async {
    await Future<void>.delayed(latency);
    return ListingMockData.categories.map(CategoryModel.fromJson).toList();
  }
}
