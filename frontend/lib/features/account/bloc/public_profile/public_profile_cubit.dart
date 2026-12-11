import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/shared/models/listing_card_item.dart';
import 'package:restore/shared/models/paged_result.dart';
import 'package:restore/features/home/repositories/home_repository.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/profile_repository.dart';
import 'public_profile_state.dart';

/// Trang hồ sơ của người khác (`/users/:id`).
class PublicProfileCubit extends Cubit<PublicProfileState> {
  PublicProfileCubit(
    this._repository,
    this.userId, {
    ChatRepository? chat,
    ApiHomeRepository? listings,
  }) : _sellerListings = listings ?? ApiHomeRepository(),
       _chat = chat ?? ApiChatRepository(),
       super(const PublicProfileState());
  factory PublicProfileCubit.forUser(
    String id, {
    ProfileRepository? repository,
  }) => PublicProfileCubit(repository ?? ApiProfileRepository(), id);
  final ApiHomeRepository _sellerListings;
  Future<ProfileData> resolve(String param) => _repository.getUser(param);
  Future<PagedResult<ListingCardItem>> sellerListings(
    String id,
    int page, {
    required String query,
    String? sort,
    required bool sold,
  }) => _sellerListings.sellerListings(
    id,
    page,
    query: query,
    sort: sort,
    sold: sold,
  );
  Future<void> setListingFavorite(String id, bool favorite) =>
      _sellerListings.setFavorite(id, favorite);
  final ChatRepository _chat;
  Future<String> startConversation(String id) => _chat.startConversation(id);
  final ProfileRepository _repository;
  final String userId;
  int _request = 0;

  Future<void> load() async {
    if (state.following || isClosed) return;
    final request = ++_request;
    if (state.profile == null) emit(const PublicProfileState());
    try {
      final profile = await resolve(userId);
      if (!isClosed && request == _request) {
        emit(PublicProfileState(profile: profile, loading: false));
      }
    } catch (_) {
      if (!isClosed && request == _request) {
        emit(
          PublicProfileState(
            profile: state.profile,
            loading: false,
            failed: state.profile == null,
          ),
        );
      }
    }
  }

  Future<void> toggleFollow() async {
    final profile = state.profile;
    if (isClosed || profile == null || state.following) return;
    _request++;
    emit(PublicProfileState(profile: profile, loading: false, following: true));
    final value = !profile.followsSeller;
    try {
      if (value) {
        await _repository.follow(userId);
      } else {
        await _repository.unfollow(userId);
      }
      if (isClosed) return;
      emit(
        PublicProfileState(
          loading: false,
          profile: profile.copyWith(
            isFollowing: value,
            followerCount: profile.followerCount + (value ? 1 : -1),
          ),
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(
          PublicProfileState(
            profile: profile,
            loading: false,
            actionFailed: true,
          ),
        );
      }
    }
  }
}
