import 'package:restore/shared/models/listing_card_item.dart';

class SimilarListingsState {
  const SimilarListingsState({
    this.items = const [],
    this.visible = 0,
    this.loading = false,
    this.failed = false,
  });
  final List<ListingCardItem> items;
  final int visible;
  final bool loading, failed;
}
