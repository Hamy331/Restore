import 'token_storage.dart';

/// Ngoài web không có nhiều tab dùng chung phiên: không cần theo dõi, trả hàm hủy rỗng.
void Function() watchSessionChanges(
  TokenStorage storage,
  String? Function() currentUserId,
) => () {};
