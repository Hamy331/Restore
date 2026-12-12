import 'package:restore/data/models/category_model.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';

/// Danh mục cho thanh lọc và gợi ý tìm kiếm (API có cache dùng chung).
/// Lỗi thì trả rỗng: thanh lọc vẫn dùng được, chỉ
/// không hiện tên danh mục đang lọc.
Future<List<CategoryModel>> loadFilterCategories() =>
    ApiCategoryRepository()
        .getCategories()
        .catchError((Object _) => const <CategoryModel>[]);
