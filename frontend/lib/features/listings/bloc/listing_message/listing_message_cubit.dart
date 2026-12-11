import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/features/chat/repositories/chat_repository.dart';
import 'package:restore/features/listings/models/product_detail.dart';
import 'listing_message_state.dart';

class ListingMessageCubit extends Cubit<ListingMessageState> {
  ListingMessageCubit({ApiChatRepository? repository})
    : _repository = repository ?? ApiChatRepository(),
      super(const ListingMessageState());
  final ApiChatRepository _repository;

  Future<String> send(
    ProductDetail detail,
    String body, {
    int? offerPrice,
  }) async {
    if (body.length > 2000) throw const FormatException('Message too long');
    if (state.body != body) {
      emit(ListingMessageState(body: body, clientId: newChatClientId()));
    }
    final clientId = state.clientId;
    final id = await _repository.startConversation(
      detail.seller.id,
      listingId: detail.listing.id,
    );
    await _repository.sendMessage(
      id,
      clientId,
      body,
      listingId: detail.listing.id,
      offerPrice: offerPrice,
    );
    if (!isClosed && state.clientId == clientId) {
      emit(const ListingMessageState());
    }
    return id;
  }
}
