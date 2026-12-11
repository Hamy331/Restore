import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/followed_partner.dart';
import '../../repositories/partner_following_repository.dart';
import 'followed_partners_state.dart';

/// Đối tác mình đang theo dõi: tab "Đối tác" ở trang Đang theo dõi và dải
/// Đối tác ở trang Đối Tác RoundStore.
class FollowedPartnersCubit extends Cubit<FollowedPartnersState> {
  FollowedPartnersCubit(this._repository)
    : super(const FollowedPartnersState());

  final PartnerFollowingRepository _repository;
  final Set<String> _pending = {};

  Future<void> load({bool more = false}) async {
    if (more && (!state.hasMore || state.loading)) return;
    final page = more ? state.page + 1 : 1;
    emit(state.copyWith(loading: true, failed: false));
    try {
      final result = await _repository.followedPartners(page: page);
      if (isClosed) return;
      emit(
        FollowedPartnersState(
          partners: [if (more) ...state.partners, ...result.items],
          page: page,
          hasMore: result.hasMore,
          total: result.totalItems ?? result.items.length,
          loading: false,
        ),
      );
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loading: false, failed: !more));
    }
  }

  /// Bỏ / theo dõi lại, cập nhật ngay rồi gọi API; lỗi thì trả về như cũ
  Future<void> toggleFollow(FollowedPartner item) async {
    if (!_pending.add(item.id)) return;
    final following = !item.partner.isFollowing;
    sync(item.id, following);
    try {
      await _repository.setFollowing(item.id, following);
    } catch (_) {
      sync(item.id, !following);
      if (!isClosed) emit(state.copyWith(actionFailed: true));
    } finally {
      _pending.remove(item.id);
    }
  }

  /// Cập nhật trạng thái theo dõi khi đổi ở trang khác (VD trang cá nhân Đối tác)
  void sync(String partnerId, bool following) {
    if (isClosed) return;
    final index = state.partners.indexWhere((item) => item.id == partnerId);
    if (index < 0 || state.partners[index].partner.isFollowing == following) {
      return;
    }
    final partners = [...state.partners];
    partners[index] = partners[index].withFollowing(following);
    emit(
      state.copyWith(
        partners: partners,
        total: state.total + (following ? 1 : -1),
      ),
    );
  }
}
