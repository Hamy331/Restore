import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/l10n/app_localizations.dart';
import '../../../../professional/views/professional/professional_view.dart';
import '../../../bloc/create_listing/create_listing_bloc.dart';
import '../../../bloc/create_listing/create_listing_event.dart';
import '../../../services/listing_video_service.dart';
import '../../../widgets/listing_video_player.dart';

/// Video sản phẩm: thẻ gọn một dòng; khi tải lên hiện tiến độ + nút huỷ,
/// khi lỗi hiện ngay tại thẻ kèm nút thử lại (không dùng snackbar thoáng qua).
class ListingVideoSection extends StatefulWidget {
  const ListingVideoSection({super.key, required this.videoUrl, this.service});
  final String? videoUrl;
  final ListingVideoService? service;
  @override
  State<ListingVideoSection> createState() => _ListingVideoSectionState();
}

class _ListingVideoSectionState extends State<ListingVideoSection> {
  late final _service = widget.service ?? ListingVideoService();
  CancelToken _cancel = CancelToken();
  late final _bloc = context.read<CreateListingBloc>();
  bool _busy = false;
  double _progress = 0;
  String? _error;
  bool _needsUpgrade = false;

  Future<void> _add() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _needsUpgrade = false;
      _cancel = CancelToken();
    });
    _bloc.add(const VideoUploadChanged(true));
    final l = AppLocalizations.of(context)!;
    try {
      if (!await _service.canAttach()) {
        if (mounted) await context.push(ProfessionalView.path);
        return;
      }
      final file = await _service.pick();
      if (file == null || !mounted) return;
      final url = await _service.upload(
        file,
        cancelToken: _cancel,
        onProgress: (sent, total) {
          if (mounted && total > 0) setState(() => _progress = sent / total);
        },
      );
      if (mounted) context.read<CreateListingBloc>().add(VideoChanged(url));
    } catch (error) {
      if (!mounted || (error is DioException && CancelToken.isCancel(error))) {
        return;
      }
      final code = error is ListingVideoException
          ? error.code
          : error is DioException
          ? (error.response?.data is Map ? error.response?.data['code'] : null)
          : null;
      // Không có phản hồi từ máy chủ: lỗi mạng, không phải lỗi file
      final offline = error is DioException && error.response == null;
      setState(() {
        _needsUpgrade = code == 'PROFESSIONAL_REQUIRED';
        _error = switch (code) {
          'VIDEO_TOO_LARGE' => l.listingVideoTooLarge,
          'VIDEO_TOO_LONG' => l.listingVideoTooLong,
          'PROFESSIONAL_REQUIRED' => l.listingVideoProfessional,
          _ when offline => l.listingVideoNetworkError,
          _ => l.listingVideoUploadError,
        };
      });
    } finally {
      if (!_bloc.isClosed) _bloc.add(const VideoUploadChanged(false));
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = 0;
        });
      }
    }
  }

  @override
  void dispose() {
    _cancel.cancel();
    if (_busy && !_bloc.isClosed) _bloc.add(const VideoUploadChanged(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final url = widget.videoUrl;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _error != null ? AppColors.error : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.actionSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.videocam_outlined,
                  color: AppColors.actionPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.listingVideoTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const _ProBadge(),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.listingVideoLimits,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (url == null && !_busy) ...[
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  key: const ValueKey('listing-video-add'),
                  onPressed: _add,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l.listingVideoAdd),
                ),
              ],
            ],
          ),
          if (_busy) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value: _progress == 0 ? null : _progress,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (_progress > 0)
                  Text(
                    '${(_progress * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                TextButton(
                  key: const ValueKey('listing-video-cancel'),
                  onPressed: _cancel.cancel,
                  child: Text(l.listingVideoCancel),
                ),
              ],
            ),
          ],
          if (_error case final message?) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
              decoration: BoxDecoration(
                color: AppColors.errorBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                  if (_needsUpgrade)
                    TextButton(
                      key: const ValueKey('listing-video-upgrade'),
                      onPressed: () => context.push(ProfessionalView.path),
                      child: Text(l.listingVideoUpgrade),
                    )
                  else
                    TextButton(
                      key: const ValueKey('listing-video-retry'),
                      onPressed: _busy ? null : _add,
                      child: Text(l.listingVideoRetry),
                    ),
                ],
              ),
            ),
          ],
          if (url != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ListingVideoPlayer(url: url),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => context.read<CreateListingBloc>().add(
                        const VideoChanged(null),
                      ),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(l.listingVideoRemove),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'PRO',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}
