import 'package:flutter/material.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';
import 'listing_drafts_mobile_view.dart';

class ListingDraftsView extends StatelessWidget {
  const ListingDraftsView({super.key, this.openId});

  /// Mở thẳng tin nháp này (từ tab Nháp của Quản lý tin)
  final String? openId;

  /// Nằm trong luồng đăng tin để dùng chung CreateListingBloc
  static const String path = '/create-listing/drafts';

  static String location({String? open}) =>
      open == null ? path : '$path?open=${Uri.encodeQueryComponent(open)}';

  @override
  Widget build(BuildContext context) {
    return TResponsiveLayout(mobile: ListingDraftsMobileView(openId: openId));
  }
}
