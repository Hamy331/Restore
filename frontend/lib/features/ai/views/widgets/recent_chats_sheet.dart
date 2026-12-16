import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../bloc/ai_assistant_cubit.dart';

/// Bảng "Chat gần đây" mở từ nút lịch sử: tải từng trang, cuộn tới cuối thì
/// tải tiếp. Chọn một cuộc chat thì đóng bảng và trả id về cho màn hình chat.
class RecentChatsSheet extends StatefulWidget {
  const RecentChatsSheet({super.key, required this.cubit});
  final AiAssistantCubit cubit;

  @override
  State<RecentChatsSheet> createState() => _RecentChatsSheetState();
}

class _RecentChatsSheetState extends State<RecentChatsSheet> {
  final _chats = <({String id, String title})>[];

  /// Id cuộc chat cuối của trang trước: trang sau bắt đầu sau id này
  String? _after;
  bool _loading = false;
  bool _failed = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted || _loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await widget.cubit.listRecent(after: _after);
      if (!mounted) return;
      final ids = _chats.map((chat) => chat.id).toSet();
      setState(() {
        _hasMore = page.isNotEmpty && page.last.id != _after;
        if (page.isNotEmpty) _after = page.last.id;
        _chats.addAll(page.where((chat) => ids.add(chat.id)));
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: _chats.isEmpty && !_hasMore
          ? Center(child: Text(l10n.aiNoRecentChats))
          : ListView.builder(
              itemCount: _chats.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                // Dòng cuối: nút thử lại nếu lỗi, không thì vòng xoay và tải trang tiếp
                if (index == _chats.length) {
                  if (_failed) {
                    return Center(
                      child: TextButton(
                        onPressed: _load,
                        child: Text(l10n.retry),
                      ),
                    );
                  }
                  if (!_loading) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _load(),
                    );
                  }
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                final chat = _chats[index];
                return ListTile(
                  title: Text(
                    chat.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.pop(context, chat.id),
                );
              },
            ),
    );
  }
}
