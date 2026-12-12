import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/features/listings/bloc/product_detail/product_detail_cubit.dart';
import 'package:restore/features/listings/models/product_detail.dart';
import 'package:restore/features/listings/repositories/product_detail_repository.dart';

/// Ghi lại từng lần lấy chi tiết tin: có phải tải lại ngầm hay không
class _Repository implements ProductDetailRepository {
  final refreshes = <bool>[];

  @override
  Future<ProductDetail> getDetail(
    String listingId, {
    bool refresh = false,
  }) async {
    refreshes.add(refresh);
    return const ProductDetail(
      listing: ListingModel(
        id: 'l1',
        ownerId: 'seller',
        title: 'Camera',
        description: '',
        price: 1000,
      ),
      seller: UserModel(
        id: 'seller',
        email: '',
        fullName: 'Shop',
        username: 'shop',
      ),
      areaLabel: '',
    );
  }

  @override
  Stream<void> changes(String listingId) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'only opening the listing counts as a view, not later reloads',
    () async {
      final repository = _Repository();
      final cubit = ProductDetailCubit(listingId: 'l1', repository: repository);
      addTearDown(cubit.close);

      await cubit.load();
      await cubit.refresh();
      await cubit.requestPurchase();

      expect(repository.refreshes, [false, true, true]);
    },
  );
}
