import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';

import '../models/partner_poster.dart';
import '../models/partner_poster_overview.dart';
import '../models/poster_draft.dart';
import '../repositories/partner_poster_repository.dart';

class PosterEditorState extends Equatable {
  const PosterEditorState({
    required this.limits,
    this.packages = const [],
    this.paidUntil,
    this.poster,
    this.title = '',
    this.imageBytes,
    this.sourceBytes,
    this.imageUrl,
    this.linkListing = false,
    this.listing,
    this.startsAt,
    this.days = 7,
    this.listings,
    this.availability,
    this.checking = false,
    this.submitting = false,
    this.showErrors = false,
  });

  final PosterLimits limits;

  /// Gói thuê (3 / 7 / 14 ngày) và giá xu
  final List<PosterPackage> packages;

  /// Hạn Professional: poster phải kết thúc trước mốc này
  final DateTime? paidUntil;

  /// Poster đang chờ duyệt cần sửa nội dung; null = thuê mới
  final PartnerPoster? poster;
  final String title;

  /// Ảnh đã cắt 1200×600 (PNG), chưa tải lên
  final Uint8List? imageBytes;

  /// Ảnh gốc vừa chọn, giữ lại để căn chỉnh lại
  final Uint8List? sourceBytes;

  /// Ảnh đã có trên server (khi sửa)
  final String? imageUrl;

  /// Bấm poster mở một tin thay vì trang cá nhân
  final bool linkListing;
  final PosterListingRef? listing;

  /// null = chạy ngay khi được duyệt
  final DateTime? startsAt;
  final int days;

  /// Tin đang bán để chọn (null = chưa tải)
  final List<PosterListingRef>? listings;

  /// Còn chỗ trang chủ cho lịch đang chọn (null = chưa kiểm tra)
  final PosterAvailability? availability;
  final bool checking;
  final bool submitting;

  /// Đã bấm gửi một lần: hiện lỗi các trường còn thiếu
  final bool showErrors;

  bool get editing => poster != null;
  bool get hasImage => imageBytes != null || (imageUrl?.isNotEmpty ?? false);
  String get trimmedTitle => title.trim();
  bool get titleValid => trimmedTitle.isNotEmpty && trimmedTitle.length <= 80;
  bool get listingValid => !linkListing || listing != null;

  /// Giá gói đang chọn (xu)
  int get price =>
      packages.where((item) => item.days == days).firstOrNull?.price ?? 0;

  /// Ngày kết thúc dự kiến (tính từ hôm nay nếu chạy ngay)
  DateTime endsAt(DateTime now) => (startsAt ?? now).add(Duration(days: days));

  /// Kết thúc sau hạn Professional thì không thuê được
  bool afterProfessional(DateTime now) =>
      paidUntil != null && endsAt(now).isAfter(paidUntil!);

  bool get slotFull => availability != null && !availability!.available;

  bool valid(DateTime now) =>
      hasImage &&
      titleValid &&
      listingValid &&
      (editing || (!slotFull && !afterProfessional(now)));

  PosterEditorState copyWith({
    String? title,
    Uint8List? imageBytes,
    Uint8List? sourceBytes,
    String? imageUrl,
    bool? linkListing,
    PosterListingRef? listing,
    DateTime? startsAt,
    bool clearStartsAt = false,
    int? days,
    List<PosterListingRef>? listings,
    PosterAvailability? availability,
    bool clearAvailability = false,
    bool? checking,
    bool? submitting,
    bool? showErrors,
  }) => PosterEditorState(
    limits: limits,
    packages: packages,
    paidUntil: paidUntil,
    poster: poster,
    title: title ?? this.title,
    imageBytes: imageBytes ?? this.imageBytes,
    sourceBytes: sourceBytes ?? this.sourceBytes,
    imageUrl: imageUrl ?? this.imageUrl,
    linkListing: linkListing ?? this.linkListing,
    listing: listing ?? this.listing,
    startsAt: clearStartsAt ? null : startsAt ?? this.startsAt,
    days: days ?? this.days,
    listings: listings ?? this.listings,
    availability: clearAvailability ? null : availability ?? this.availability,
    checking: checking ?? this.checking,
    submitting: submitting ?? this.submitting,
    showErrors: showErrors ?? this.showErrors,
  );

  @override
  List<Object?> get props => [
    limits,
    packages,
    paidUntil,
    poster,
    title,
    imageBytes,
    sourceBytes,
    imageUrl,
    linkListing,
    listing,
    startsAt,
    days,
    listings,
    availability,
    checking,
    submitting,
    showErrors,
  ];
}

/// Kết quả gửi duyệt
sealed class PosterSubmitResult {
  const PosterSubmitResult();
}

class PosterSubmitted extends PosterSubmitResult {
  const PosterSubmitted(this.poster);
  final PartnerPoster poster;
}

class PosterSubmitFailed extends PosterSubmitResult {
  const PosterSubmitFailed(this.code, {this.until, this.nextStartsAt});
  final String code;
  final DateTime? until;
  final DateTime? nextStartsAt;
}

/// Trang thuê poster mới hoặc sửa nội dung poster đang chờ duyệt
class PosterEditorCubit extends Cubit<PosterEditorState>
    with SafeEmit<PosterEditorState> {
  PosterEditorCubit({
    required PartnerPosterRepository repository,
    required PartnerPosterOverview overview,
    PartnerPoster? poster,
  }) : _repository = repository,
       super(_initial(overview, poster));

  final PartnerPosterRepository _repository;
  int _checkVersion = 0;

  static PosterEditorState _initial(
    PartnerPosterOverview overview,
    PartnerPoster? poster,
  ) {
    final days = overview.packages.map((item) => item.days).toList();
    if (poster == null) {
      return PosterEditorState(
        limits: overview.limits,
        packages: overview.packages,
        paidUntil: overview.paidUntil,
        days: days.contains(7) || days.isEmpty ? 7 : days.first,
      );
    }
    final listing = poster.listing;
    return PosterEditorState(
      limits: overview.limits,
      packages: overview.packages,
      paidUntil: overview.paidUntil,
      poster: poster,
      title: poster.title,
      imageUrl: poster.imageUrl,
      linkListing: listing != null && listing.available,
      listing: listing != null && listing.available ? listing : null,
      startsAt: poster.startsAt,
      days: poster.days ?? 7,
    );
  }

  /// Kiểm tra chỗ trang chủ cho lịch đang chọn (chỉ khi thuê mới)
  Future<void> checkAvailability() async {
    if (state.editing) return;
    final version = ++_checkVersion;
    emit(state.copyWith(checking: true, clearAvailability: true));
    try {
      final result = await _repository.availability(
        state.days,
        startsAt: state.startsAt,
      );
      if (version != _checkVersion) return;
      emit(state.copyWith(availability: result, checking: false));
    } catch (_) {
      if (version != _checkVersion) return;
      emit(state.copyWith(checking: false));
    }
  }

  /// Tải danh sách tin đang bán (một lần)
  Future<void> loadListings() async {
    if (state.listings != null) return;
    try {
      emit(state.copyWith(listings: await _repository.myListings()));
    } catch (_) {
      emit(state.copyWith(listings: const []));
    }
  }

  void setTitle(String value) => emit(state.copyWith(title: value));

  /// Ảnh đã cắt ở màn căn chỉnh ([source] là ảnh gốc để căn lại)
  void setImage(Uint8List cropped, {Uint8List? source}) =>
      emit(state.copyWith(imageBytes: cropped, sourceBytes: source));

  void setLinkListing(bool value) {
    emit(state.copyWith(linkListing: value));
    if (value) loadListings();
  }

  void setListing(PosterListingRef listing) =>
      emit(state.copyWith(listing: listing, linkListing: true));

  void setStartsAt(DateTime? value) {
    if (state.editing) return;
    emit(
      value == null
          ? state.copyWith(clearStartsAt: true)
          : state.copyWith(startsAt: value),
    );
    checkAvailability();
  }

  void setDays(int value) {
    if (state.editing || !state.packages.any((item) => item.days == value)) {
      return;
    }
    emit(state.copyWith(days: value));
    checkAvailability();
  }

  /// Tải ảnh (nếu chọn ảnh mới) rồi gửi duyệt
  Future<PosterSubmitResult?> submit() async {
    if (state.submitting) return null;
    if (!state.valid(DateTime.now())) {
      emit(state.copyWith(showErrors: true));
      return null;
    }
    emit(state.copyWith(submitting: true, showErrors: true));
    try {
      final cropped = state.imageBytes;
      final imageUrl = cropped != null
          ? await _repository.uploadImage(cropped)
          : state.imageUrl!;
      final draft = PosterDraft(
        title: state.trimmedTitle,
        imageUrl: imageUrl,
        days: state.days,
        listingId: state.linkListing ? state.listing?.id : null,
        startsAt: state.startsAt,
      );
      final poster = state.poster;
      final saved = poster == null
          ? await _repository.create(draft)
          : await _repository.update(poster.id, draft);
      return PosterSubmitted(saved);
    } on PartnerPosterException catch (error) {
      if (error.code == 'POSTER_SLOT_FULL') {
        final start = state.startsAt ?? DateTime.now();
        emit(
          state.copyWith(
            availability: PosterAvailability(
              startsAt: start,
              endsAt: state.endsAt(DateTime.now()),
              price: state.price,
              available: false,
              nextStartsAt: error.nextStartsAt,
            ),
          ),
        );
      }
      return PosterSubmitFailed(
        error.code,
        until: error.until,
        nextStartsAt: error.nextStartsAt,
      );
    } catch (_) {
      return const PosterSubmitFailed('NETWORK');
    } finally {
      emit(state.copyWith(submitting: false));
    }
  }
}
