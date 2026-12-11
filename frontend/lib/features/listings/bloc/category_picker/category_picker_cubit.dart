import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'category_picker_state.dart';

class CategoryPickerCubit extends Cubit<CategoryPickerState> {
  CategoryPickerCubit({CategoryRepository? repository})
    : _repository = repository ?? ApiCategoryRepository(),
      super(const CategoryPickerState());
  final CategoryRepository _repository;
  Future<void> showAll() async {
    emit(const CategoryPickerState(showAll: true));
    try {
      final categories = await _repository.getCategories();
      if (!isClosed) {
        emit(CategoryPickerState(showAll: true, categories: categories));
      }
    } catch (_) {
      if (!isClosed) {
        emit(const CategoryPickerState(showAll: true, failed: true));
      }
    }
  }
}
