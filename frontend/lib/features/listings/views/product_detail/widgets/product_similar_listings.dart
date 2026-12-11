import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/listings/bloc/similar_listings/similar_listings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:go_router/go_router.dart';
import 'package:restore/features/auth/utils/auth_route_guard.dart';
import 'package:restore/features/auth/bloc/auth/auth_context.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/models/listing_card_item.dart';

import 'package:restore/shared/widgets/listing/app_listing_card.dart';
import 'package:restore/shared/widgets/listing/app_listing_sliver_grid.dart';

class ProductSimilarListings extends StatelessWidget {
  const ProductSimilarListings({
    super.key,
    required this.listingId,
    required this.categoryId,
    required this.scrollController,
  });

  final String listingId;
  final String categoryId;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SimilarListingsCubit(listingId),
    child: _ProductSimilarListingsBody(
      listingId: listingId,
      categoryId: categoryId,
      scrollController: scrollController,
    ),
  );
}

class _ProductSimilarListingsBody extends StatefulWidget {
  const _ProductSimilarListingsBody({
    required this.listingId,
    required this.categoryId,
    required this.scrollController,
  });
  final String listingId;
  final String categoryId;
  final ScrollController scrollController;
  @override
  State<_ProductSimilarListingsBody> createState() =>
      _ProductSimilarListingsState();
}

class _ProductSimilarListingsState extends State<_ProductSimilarListingsBody> {
  late final _cubit = context.read<SimilarListingsCubit>();
  Future<void> _load() => _cubit.load(widget.categoryId);

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final position = widget.scrollController.position;
    if (!_cubit.state.failed &&
        position.userScrollDirection == ScrollDirection.reverse &&
        position.extentAfter < 120) {
      _load();
    }
  }

  Future<void> _favorite(ListingCardItem item) async {
    if (!context.isSignedIn) {
      context.push(loginPath(from: '/listings/${widget.listingId}'));
      return;
    }
    await _cubit.toggleFavorite(item);
  }

  Future<void> _open(ListingCardItem item) async {
    final id = item.listing.id;
    final favorite = await context.push<bool>(
      '/listings/$id',
      extra: item.listing,
    );
    if (mounted && favorite != null) _cubit.updateFavorite(id, favorite);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SimilarListingsCubit>().state;
    final l10n = AppLocalizations.of(context)!;
    return SliverMainAxisGroup(
      slivers: [
        if (state.visible > 0 || state.loading || state.failed)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                l10n.similarListings,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        if (state.visible > 0)
          AppListingSliverGrid(
            items: state.items.take(state.visible).toList(),
            itemBuilder: (_, item) => AppListingCard(
              item: item,
              onTap: () => _open(item),
              onFavoriteTap: () => _favorite(item),
            ),
          ),
        if (state.loading)
          const SliverToBoxAdapter(child: LinearProgressIndicator()),
        if (state.failed)
          SliverToBoxAdapter(
            child: TextButton(onPressed: _load, child: Text(l10n.retry)),
          ),
      ],
    );
  }
}
