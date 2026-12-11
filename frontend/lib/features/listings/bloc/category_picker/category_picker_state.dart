import 'package:restore/data/models/category_model.dart';

class CategoryPickerState {
  const CategoryPickerState({
    this.showAll = false,
    this.categories,
    this.failed = false,
  });
  final bool showAll, failed;
  final List<CategoryModel>? categories;
}
