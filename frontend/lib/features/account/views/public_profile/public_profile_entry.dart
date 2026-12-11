import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/account/bloc/public_profile/public_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/routes/profile_path.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/loading/app_loading_indicator.dart';

import '../../models/profile_models.dart';
import '../../repositories/profile_repository.dart';
import '../reviews/seller_reviews_view.dart';
import 'public_profile_view.dart';

/// Cửa vào trang hồ sơ công khai, dùng chung cho `/u/@tên` và `/users/<id>`.
///
/// Tải hồ sơ theo [param] (tên có `@` hoặc id) để biết id thật, rồi:
/// - vào bằng `/users/<id>` mà hồ sơ có tên người dùng: đổi sang `/u/@tên`;
/// - mở trang hồ sơ với id thật (bài viết, theo dõi... cần id).
/// [openReviews] (liên kết `?tab=reviews`) mở thẳng trang đánh giá.
class PublicProfileEntry extends StatelessWidget {
  const PublicProfileEntry({
    super.key,
    required this.param,
    this.openReviews = false,
    this.repository,
    this.profileBuilder,
  });

  final String param;
  final bool openReviews;
  final ProfileRepository? repository;

  /// Thay trang hồ sơ đã tải (chỉ dùng trong test)
  @visibleForTesting
  final Widget Function(ProfileData profile)? profileBuilder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PublicProfileCubit.forUser(param, repository: repository),
    child: _PublicProfileEntryBody(
      param: param,
      openReviews: openReviews,
      repository: repository,
      profileBuilder: profileBuilder,
    ),
  );
}

class _PublicProfileEntryBody extends StatefulWidget {
  const _PublicProfileEntryBody({
    required this.param,
    required this.openReviews,
    required this.repository,
    required this.profileBuilder,
  });
  final String param;
  final bool openReviews;
  final ProfileRepository? repository;
  final Widget Function(ProfileData profile)? profileBuilder;
  @override
  State<_PublicProfileEntryBody> createState() => _PublicProfileEntryState();
}

class _PublicProfileEntryState extends State<_PublicProfileEntryBody> {
  ProfileData? _profile;
  bool _failed = false;

  /// Hồ sơ tải gần nhất, giữ lại để khỏi tải lần nữa khi đổi sang `/u/@tên`
  ProfileData? _fetched;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// `context.replace` giữ nguyên khóa trang nên State này được dùng lại với
  /// [PublicProfileEntry.param] mới (VD `/users/<id>` → `/u/@tên`): phải tự
  /// hiện hồ sơ / tải lại, không thì kẹt ở vòng xoay.
  @override
  void didUpdateWidget(_PublicProfileEntryBody old) {
    super.didUpdateWidget(old);
    if (old.param == widget.param && old.openReviews == widget.openReviews) {
      return;
    }
    final fetched = _fetched;
    final handle = usernameFromHandle(widget.param);
    _failed = false;
    if (fetched != null &&
        !widget.openReviews &&
        (widget.param == fetched.id ||
            (handle != null && handle == fetched.username))) {
      _profile = fetched;
    } else {
      _profile = null;
      _load();
    }
  }

  void _retry() {
    setState(() => _failed = false);
    _load();
  }

  Future<void> _load() async {
    final param = widget.param;
    try {
      final profile = await context.read<PublicProfileCubit>().resolve(param);
      // Đã chuyển sang hồ sơ khác trong lúc tải thì bỏ kết quả cũ
      if (!mounted || param != widget.param) return;
      _fetched = profile;
      final canonical = profilePath(id: profile.id, username: profile.username);
      if (widget.openReviews) {
        context.replace(SellerReviewsView.location(profile.id));
      } else if (usernameFromHandle(param) == null &&
          canonical != '/users/${profile.id}') {
        context.replace(canonical);
      } else {
        setState(() => _profile = profile);
      }
    } catch (_) {
      if (mounted && param == widget.param) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile != null) {
      final builder = widget.profileBuilder;
      if (builder != null) return builder(profile);
      return PublicProfileView(
        userId: profile.id,
        repository: widget.repository,
      );
    }
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
      ),
      body: Center(
        child: _failed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.accUserNotFound),
                  TextButton(onPressed: _retry, child: Text(l.retry)),
                ],
              )
            : const AppLoadingIndicator(),
      ),
    );
  }
}
