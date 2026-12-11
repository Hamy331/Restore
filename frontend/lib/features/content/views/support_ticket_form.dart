import 'package:restore/features/content/bloc/support/support_cubit.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/services/image_upload_service.dart';
import 'package:restore/services/media_picker_service.dart';
import 'package:restore/shared/widgets/app_action_buttons.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../models/support_ticket.dart';
import '../repositories/support_repository.dart';

/// Chọn tối đa [limit] ảnh từ thư viện, trả về byte từng ảnh
typedef PickSupportPhotos = Future<List<Uint8List>> Function(int limit);

/// Tải một ảnh lên khu riêng support, trả về đường dẫn `/api/v1/media/support/...`
typedef UploadSupportPhoto = Future<String> Function(Uint8List bytes);

Future<List<Uint8List>> _pickFromGallery(int limit) async => [
  for (final path in await MediaPickerService().pickImages(
    source: MediaSource.gallery,
    limit: limit,
  ))
    await XFile(path).readAsBytes(),
];

Future<String> _uploadToSupport(Uint8List bytes) =>
    ImageUploadService().uploadBytes(bytes, purpose: ImagePurpose.support);

/// Gửi yêu cầu hỗ trợ mới (kèm tối đa 5 ảnh): bottom sheet trên mobile, dialog trên desktop.
/// Trả về id yêu cầu vừa tạo, null nếu người dùng đóng.
Future<String?> showSupportTicketForm(
  BuildContext context,
  SupportCubit cubit, {
  PickSupportPhotos pickPhotos = _pickFromGallery,
  UploadSupportPhoto uploadPhoto = _uploadToSupport,
}) {
  final form = _TicketForm(
    cubit: cubit,
    pickPhotos: pickPhotos,
    uploadPhoto: uploadPhoto,
  );
  if (isDesktopLayout(context)) {
    return showDialog<String>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: form,
        ),
      ),
    );
  }
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: form,
    ),
  );
}

class _TicketForm extends StatefulWidget {
  const _TicketForm({
    required this.cubit,
    required this.pickPhotos,
    required this.uploadPhoto,
  });
  final SupportCubit cubit;
  final PickSupportPhotos pickPhotos;
  final UploadSupportPhoto uploadPhoto;

  @override
  State<_TicketForm> createState() => _TicketFormState();
}

class _TicketFormState extends State<_TicketForm> {
  final _subject = TextEditingController();
  final _content = TextEditingController();
  bool _busy = false;
  String? _error;

  /// Ảnh đã chọn (byte để xem trước và tải lên khi gửi)
  final List<Uint8List> _images = [];

  @override
  void initState() {
    super.initState();
    _subject.addListener(_changed);
    _content.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _subject.dispose();
    _content.dispose();
    super.dispose();
  }

  bool get _valid {
    final subject = _subject.text.trim().length;
    final content = _content.text.trim().length;
    return subject >= supportSubjectMin &&
        subject <= supportSubjectMax &&
        content >= supportContentMin &&
        content <= supportContentMax;
  }

  Future<void> _pickImages() async {
    final room = supportImagesMax - _images.length;
    if (_busy || room <= 0) return;
    try {
      final picked = await widget.pickPhotos(room);
      if (mounted && picked.isNotEmpty) {
        setState(() {
          _images.addAll(picked.take(supportImagesMax - _images.length));
          _error = null;
        });
      }
    } on PlatformException {
      // Từ chối quyền thư viện ảnh: giữ nguyên form
    }
  }

  Future<void> _send() async {
    if (_busy || !_valid) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final images = [
        for (final bytes in _images) await widget.uploadPhoto(bytes),
      ];
      final id = await widget.cubit.create(
        _subject.text.trim(),
        _content.text.trim(),
        images: images,
      );
      if (mounted) Navigator.of(context).pop(id);
    } on ImageTooLargeException {
      if (mounted) setState(() => _error = l10n.helpPhotoTooLarge);
    } on DioException {
      if (mounted) setState(() => _error = l10n.helpPhotoUploadError);
    } on SupportException catch (error) {
      if (mounted) {
        setState(
          () => _error =
              error.message ?? AppLocalizations.of(context)!.helpSendError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final desktop = isDesktopLayout(context);
    const label = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
    );
    const hint = TextStyle(fontSize: 12, color: AppColors.textSecondary);
    return SingleChildScrollView(
      key: const ValueKey('support-ticket-form'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!desktop)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.helpSendRequest,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.close,
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                icon: const Icon(AppIcons.close),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.helpSubjectLabel, style: label),
          const SizedBox(height: 6),
          TextField(
            key: const ValueKey('support-subject'),
            controller: _subject,
            enabled: !_busy,
            maxLength: supportSubjectMax,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(counterText: ''),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.helpSubjectRange(supportSubjectMin, supportSubjectMax),
                  style: hint,
                ),
              ),
              Text('${_subject.text.length}/$supportSubjectMax', style: hint),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.helpContentLabel, style: label),
          const SizedBox(height: 6),
          TextField(
            key: const ValueKey('support-content'),
            controller: _content,
            enabled: !_busy,
            minLines: 4,
            maxLines: 8,
            maxLength: supportContentMax,
            decoration: const InputDecoration(counterText: ''),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(l10n.helpPhotosLabel, style: label)),
              Text(
                l10n.helpPhotosCount(_images.length, supportImagesMax),
                style: hint,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            key: const ValueKey('support-photos'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, bytes) in _images.indexed)
                _PhotoThumb(
                  key: ValueKey('support-photo-$index'),
                  bytes: bytes,
                  removeLabel: l10n.helpRemovePhoto,
                  onRemove: _busy
                      ? null
                      : () => setState(() => _images.removeAt(index)),
                ),
              if (_images.length < supportImagesMax)
                _AddPhoto(
                  label: l10n.helpAddPhoto,
                  onTap: _busy ? null : _pickImages,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(AppIcons.lock, size: 18, color: AppColors.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.helpNoPasswordWarning,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: AppColors.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 16),
          AppPrimaryActionButton(
            key: const ValueKey('support-send'),
            label: l10n.helpSendAction,
            isLoading: _busy,
            onPressed: _valid && !_busy ? _send : null,
          ),
        ],
      ),
    );
  }
}

const _thumbSize = 72.0;

/// Ảnh đã chọn, nút x ở góc để bỏ
class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({
    super.key,
    required this.bytes,
    required this.removeLabel,
    required this.onRemove,
  });
  final Uint8List bytes;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _thumbSize,
    height: _thumbSize,
    child: Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(bytes, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: Tooltip(
                message: removeLabel,
                child: Semantics(
                  button: true,
                  label: removeLabel,
                  child: const Padding(
                    padding: EdgeInsets.all(3),
                    child: Icon(AppIcons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Ô thêm ảnh, ẩn khi đã đủ 5 ảnh
class _AddPhoto extends StatelessWidget {
  const _AddPhoto({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      key: const ValueKey('support-add-photo'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: _thumbSize,
        height: _thumbSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: const Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.textSecondary,
        ),
      ),
    ),
  );
}
