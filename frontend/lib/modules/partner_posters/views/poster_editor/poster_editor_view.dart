import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/ui/layouts/t_responsive_layout.dart';
import 'package:restore/services/media_picker_service.dart';

import '../../bloc/poster_editor_cubit.dart';
import '../../models/partner_poster.dart';
import '../../models/partner_poster_overview.dart';
import '../../repositories/partner_poster_repository.dart';
import 'poster_editor_mobile_view.dart';

/// Dữ liệu mở trang tạo / sửa poster (truyền qua `extra` của go_router)
class PosterEditorArgs {
  const PosterEditorArgs({
    required this.overview,
    this.poster,
    this.repository,
  });

  /// Gói, giá, hạn mức và hạn Professional
  final PartnerPosterOverview overview;

  /// Poster đang chờ duyệt cần sửa; null = thuê mới
  final PartnerPoster? poster;
  final PartnerPosterRepository? repository;
}

/// Route `/partner-posters/editor`: thuê poster mới hoặc sửa nội dung poster
/// đang chờ duyệt. Trả về true khi đã gửi.
class PosterEditorView extends StatelessWidget {
  const PosterEditorView({super.key, required this.args, this.picker});

  final PosterEditorArgs args;

  /// Thay bộ chọn ảnh khi test
  final MediaPickerService? picker;

  static const String path = '/partner-posters/editor';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PosterEditorCubit(
      repository: args.repository ?? PartnerPosterRepository(),
      overview: args.overview,
      poster: args.poster,
    )..checkAvailability(),
    child: TResponsiveLayout(mobile: PosterEditorMobileView(picker: picker)),
  );
}
