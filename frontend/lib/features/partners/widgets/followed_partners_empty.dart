import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/feedback_view.dart';

/// Chưa theo dõi Đối tác nào: mời sang trang Đối Tác RoundStore
class FollowedPartnersEmpty extends StatelessWidget {
  const FollowedPartnersEmpty({super.key, required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FeedbackView(
      icon: AppIcons.shop,
      title: l.followPartnersEmpty,
      message: l.followPartnersEmptyHint,
      action: FilledButton(
        onPressed: onBrowse,
        child: Text(l.followPartnersBrowse),
      ),
    );
  }
}
