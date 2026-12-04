import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import '../../professional/views/professional/professional_view.dart';

/// Personal vẫn xem và tương tác; quyền viết bài lấy từ hồ sơ mới nhất.
class FeedProfessionalInvitation extends StatelessWidget {
  const FeedProfessionalInvitation({super.key, this.onReturn});
  final Future<void> Function()? onReturn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.feedProfessionalRequired),
          TextButton(
            onPressed: () async {
              await context.push(ProfessionalView.path);
              await onReturn?.call();
            },
            child: Text(l.professionalTitle),
          ),
        ],
      ),
    );
  }
}
