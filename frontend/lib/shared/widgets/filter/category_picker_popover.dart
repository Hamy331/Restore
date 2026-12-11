import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/listings/bloc/category_picker/category_picker_cubit.dart';
import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/shared/widgets/filter/filter_popover.dart';

/// Danh mục được chọn: [category] null là "Tất cả danh mục",
/// [subcategoryId] null là "Tất cả `danh mục cha`"
class CategoryPick {
  final CategoryModel? category;
  final String? subcategoryId;

  const CategoryPick(this.category, [this.subcategoryId]);
}

/// Bảng danh mục khi bấm chip danh mục trên thanh lọc: nút quay
/// lại + tên danh mục cha, dòng "Tất cả `danh mục`" và các danh mục con (dòng
/// đang chọn tô màu). Quay lại thì ra danh sách mọi danh mục cha.
///
/// [category] null (chưa lọc danh mục, VD trang tìm kiếm) thì mở thẳng danh
/// sách danh mục cha. [allowAll] thêm dòng "Tất cả danh mục" để bỏ lọc.
/// [parentsOnly] chỉ chọn danh mục cha (luôn mở danh sách danh mục cha).
Future<CategoryPick?> showCategoryPicker(
  BuildContext anchor, {
  required CategoryModel? category,
  required String? subcategoryId,
  bool allowAll = false,
  bool parentsOnly = false,
  CategoryRepository? repository,
}) => showFilterPopover<CategoryPick>(
  anchor,
  builder: (_) => BlocProvider(
    create: (_) {
      final cubit = CategoryPickerCubit(repository: repository);
      if (category == null || parentsOnly) cubit.showAll();
      return cubit;
    },
    child: _CategoryPicker(
      category: category,
      subcategoryId: subcategoryId,
      allowAll: allowAll,
    ),
  ),
);

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.category,
    required this.subcategoryId,
    required this.allowAll,
  });

  final CategoryModel? category;
  final String? subcategoryId;
  final bool allowAll;

  Widget _row(String label, bool selected, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected ? AppColors.actionPrimary : AppColors.textPrimary,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final category = this.category;
    final state = context.watch<CategoryPickerCubit>().state;
    void pick(CategoryPick value) => Navigator.of(context).pop(value);
    if (state.showAll || category == null) {
      return FilterPanel(
        title: l10n.categoryPickerTitle,
        onClear: allowAll ? () => pick(const CategoryPick(null)) : null,
        child: Builder(
          builder: (context) {
            final items = state.categories;
            if (items == null) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: state.failed
                      ? Text(l10n.listingFilterCategoryError)
                      : const CircularProgressIndicator(),
                ),
              );
            }
            return ListView(
              shrinkWrap: true,
              children: [
                if (allowAll)
                  _row(
                    l10n.categoryPickerTitle,
                    category == null,
                    () => pick(const CategoryPick(null)),
                  ),
                for (final item in items)
                  _row(
                    item.name.of(context),
                    item.id == category?.id,
                    () => pick(CategoryPick(item)),
                  ),
              ],
            );
          },
        ),
      );
    }
    final name = category.name.of(context);
    void clear() => pick(CategoryPick(category));
    return FilterPanel(
      title: name,
      onBack: context.read<CategoryPickerCubit>().showAll,
      onClear: clear,
      child: ListView(
        shrinkWrap: true,
        children: [
          _row(l10n.listingFilterAllOf(name), subcategoryId == null, clear),
          for (final item in category.subcategories)
            _row(
              item.name.of(context),
              item.id == subcategoryId,
              () => pick(CategoryPick(category, item.id)),
            ),
        ],
      ),
    );
  }
}
