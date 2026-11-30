import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import '../../../../my_shop/views/professional/professional_view.dart';
import '../../../bloc/create_listing/create_listing_bloc.dart';
import '../../../bloc/create_listing/create_listing_event.dart';
import '../../../services/listing_video_service.dart';
import '../../../widgets/listing_video_player.dart';

class ListingVideoSection extends StatefulWidget {
  const ListingVideoSection({super.key, required this.videoUrl, this.service});
  final String? videoUrl;
  final ListingVideoService? service;
  @override
  State<ListingVideoSection> createState() => _ListingVideoSectionState();
}

class _ListingVideoSectionState extends State<ListingVideoSection> {
  late final _service = widget.service ?? ListingVideoService();
  final _cancel = CancelToken();
  late final _bloc = context.read<CreateListingBloc>();
  bool _busy = false;
  double _progress = 0;
  Future<void> _add() async {
    if (_busy) return;
    setState(() => _busy = true);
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
      final message = switch (code) {
        'VIDEO_TOO_LARGE' => l.listingVideoTooLarge,
        'VIDEO_TOO_LONG' => l.listingVideoTooLong,
        'PROFESSIONAL_REQUIRED' => l.listingVideoProfessional,
        _ => l.listingVideoUploadError,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.listingVideoTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        Text(l.listingVideoLimits),
        if (widget.videoUrl case final url?) ...[
          ListingVideoPlayer(url: url),
          TextButton(
            onPressed: _busy
                ? null
                : () => context.read<CreateListingBloc>().add(
                    const VideoChanged(null),
                  ),
            child: Text(l.listingVideoRemove),
          ),
        ] else
          OutlinedButton.icon(
            key: const ValueKey('listing-video-add'),
            onPressed: _busy ? null : _add,
            icon: const Icon(Icons.video_library_outlined),
            label: Text(l.listingVideoAdd),
          ),
        if (_busy)
          LinearProgressIndicator(value: _progress == 0 ? null : _progress),
      ],
    );
  }
}
