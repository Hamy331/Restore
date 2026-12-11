import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/core/blocs/safe_emit.dart';

import '../models/professional.dart';
import '../repositories/professional_repository.dart';

enum ProfessionalLoadStatus { loading, ready, failure }

class ProfessionalState extends Equatable {
  const ProfessionalState({
    this.status = ProfessionalLoadStatus.loading,
    this.subscription,
    this.quote,
    this.months,
    this.quoting = false,
    this.paying = false,
    this.refreshing = false,
    this.paymentUncertain = false,
    this.termsAccepted = false,
    this.errorCode,
  });

  final ProfessionalLoadStatus status;
  final ProfessionalSubscription? subscription;
  final ProfessionalQuote? quote;
  final int? months;
  final bool quoting;
  final bool paying;
  final bool refreshing;
  final bool paymentUncertain;

  /// Đã tick đồng ý hợp đồng Professional (bắt buộc trước khi trả)
  final bool termsAccepted;
  final String? errorCode;

  bool get canPay =>
      !paying &&
      !quoting &&
      !refreshing &&
      !paymentUncertain &&
      termsAccepted &&
      errorCode == null &&
      quote != null &&
      quote!.months == months;

  ProfessionalState copyWith({
    ProfessionalLoadStatus? status,
    ProfessionalSubscription? subscription,
    ProfessionalQuote? quote,
    int? months,
    bool? quoting,
    bool? paying,
    bool? refreshing,
    bool? paymentUncertain,
    bool? termsAccepted,
    String? errorCode,
    bool clearQuote = false,
    bool clearError = false,
  }) => ProfessionalState(
    status: status ?? this.status,
    subscription: subscription ?? this.subscription,
    quote: clearQuote ? null : quote ?? this.quote,
    months: months ?? this.months,
    quoting: quoting ?? this.quoting,
    paying: paying ?? this.paying,
    refreshing: refreshing ?? this.refreshing,
    paymentUncertain: paymentUncertain ?? this.paymentUncertain,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
  );

  @override
  List<Object?> get props => [
    status,
    subscription,
    quote,
    months,
    quoting,
    paying,
    refreshing,
    paymentUncertain,
    termsAccepted,
    errorCode,
  ];
}

class ProfessionalCubit extends Cubit<ProfessionalState>
    with SafeEmit<ProfessionalState> {
  ProfessionalCubit(this.repository) : super(const ProfessionalState());

  final ProfessionalRepository repository;
  int _loadVersion = 0;
  int _quoteVersion = 0;

  Future<void> load({bool showLoading = true}) async {
    if (isClosed || state.paying) return;
    final version = ++_loadVersion;
    ++_quoteVersion;
    emit(
      state.copyWith(
        status: showLoading || state.subscription == null
            ? ProfessionalLoadStatus.loading
            : ProfessionalLoadStatus.ready,
        quoting: true,
        refreshing: true,
        clearQuote: true,
        clearError: true,
      ),
    );
    try {
      final subscription = await repository.load();
      if (isClosed || version != _loadVersion) return;
      final config = subscription.config;
      final quote = subscription.quote;
      if (config == null || quote == null || !config.allows(quote.months)) {
        throw const FormatException(
          'Missing Professional configuration or quote',
        );
      }
      final selected = state.months;
      final months = selected != null && config.allows(selected)
          ? selected
          : quote.months;
      ++_quoteVersion;
      emit(
        state.copyWith(
          status: ProfessionalLoadStatus.ready,
          subscription: subscription,
          months: months,
          quote: quote.months == months ? quote : null,
          clearQuote: quote.months != months,
          quoting: false,
          refreshing: false,
          paymentUncertain: false,
          clearError: true,
        ),
      );
      if (quote.months != months) await selectMonths(months, force: true);
    } catch (error) {
      if (isClosed || version != _loadVersion) return;
      emit(
        state.copyWith(
          status: state.subscription == null
              ? ProfessionalLoadStatus.failure
              : ProfessionalLoadStatus.ready,
          quoting: false,
          refreshing: false,
          errorCode: error is ProfessionalActionException
              ? error.code
              : 'NETWORK',
        ),
      );
    }
  }

  void acceptTerms(bool value) {
    if (isClosed || state.paying) return;
    emit(
      state.copyWith(
        termsAccepted: value,
        clearError:
            state.errorCode == ProfessionalActionException.termsNotAccepted,
      ),
    );
  }

  /// Chỉ nhận báo giá mới nhất khi người dùng đổi tháng liên tiếp.
  Future<void> selectMonths(int months, {bool force = false}) async {
    if (isClosed ||
        state.paying ||
        state.refreshing ||
        state.paymentUncertain) {
      return;
    }
    final config = state.subscription?.config;
    if (config == null) return;
    if (!config.allows(months)) {
      ++_quoteVersion;
      emit(
        state.copyWith(
          quoting: false,
          clearQuote: true,
          errorCode: ProfessionalActionException.invalidMonths,
        ),
      );
      return;
    }
    if (!force && state.months == months && state.quote?.months == months) {
      return;
    }
    final version = ++_quoteVersion;
    emit(
      state.copyWith(
        months: months,
        quoting: true,
        clearQuote: true,
        clearError: true,
      ),
    );
    try {
      final quote = await repository.quote(months);
      if (isClosed || version != _quoteVersion) return;
      if (quote.months != months) {
        throw const FormatException(
          'Professional quote does not match selection',
        );
      }
      emit(state.copyWith(quote: quote, quoting: false, clearError: true));
    } catch (error) {
      if (isClosed || version != _quoteVersion) return;
      emit(
        state.copyWith(
          quoting: false,
          clearQuote: true,
          errorCode: error is ProfessionalActionException
              ? error.code
              : 'NETWORK',
        ),
      );
    }
  }

  /// Chặn mua hai lần và giữ nguyên số tháng của báo giá đang xác nhận.
  Future<bool> subscribe() async {
    if (isClosed || !state.canPay || state.quote == null) return false;
    final subscription = state.subscription!;
    final months = state.quote!.months;
    ++_loadVersion;
    ++_quoteVersion;
    emit(state.copyWith(paying: true, clearError: true));
    try {
      final receipt = await repository.subscribe(
        months,
        subscription.termsVersion,
      );
      if (isClosed) return true;
      emit(
        state.copyWith(
          subscription: subscription.withPayment(receipt, DateTime.now()),
          paying: false,
          clearQuote: true,
        ),
      );
      await load(showLoading: false);
      return true;
    } catch (error) {
      if (!isClosed) {
        final invalid =
            error is ProfessionalActionException &&
            error.code == ProfessionalActionException.invalidMonths;
        final terms =
            error is ProfessionalActionException &&
            error.code == ProfessionalActionException.termsNotAccepted;
        final uncertain = error is! ProfessionalActionException;
        emit(
          state.copyWith(
            paying: false,
            clearQuote: invalid || uncertain,
            paymentUncertain: uncertain,
            termsAccepted: terms ? false : null,
            errorCode: uncertain
                ? 'NETWORK'
                : invalid || terms
                ? error.code
                : null,
          ),
        );
      }
      rethrow;
    }
  }
}
