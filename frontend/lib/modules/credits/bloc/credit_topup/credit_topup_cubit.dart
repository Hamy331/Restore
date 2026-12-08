import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/data/models/enums/credit_enums.dart';

import '../../models/topup_step.dart';
import '../../repositories/credit_repository.dart';
import 'credit_topup_state.dart';

/// Luồng nạp xu trên một trang: chọn gói → xác nhận → trả tiền → kết quả.
///
/// App không tự cộng xu: chỉ tạo đơn rồi hỏi lại trạng thái. Backend đổi đơn
/// sang PAID khi SePay xác nhận (hoặc khi bấm giả lập ở chế độ thử).
class CreditTopupCubit extends Cubit<CreditTopupState> {
  CreditTopupCubit({
    required CreditRepository repository,
    this.pollInterval = const Duration(seconds: 5),
  }) : _repository = repository,
       super(const CreditTopupState());

  final CreditRepository _repository;

  /// Khoảng hỏi lại trạng thái trong khi chờ chuyển khoản VietQR
  final Duration pollInterval;
  Timer? _poll;

  /// Đơn được mở sẵn bằng [resume], để tải lại khi lỗi mạng
  String? _resumeId;

  /// Tải lại sau lỗi: đơn mở sẵn thì hỏi lại đơn đó, không thì tải gói nạp
  Future<void> reload() {
    final id = _resumeId;
    return id == null ? load() : resume(id);
  }

  /// Tải gói; [preselectId] chọn sẵn một gói, [need] chọn gói nhỏ nhất có
  /// đủ số xu còn thiếu, không có thì chọn gói phổ biến
  Future<void> load({String? preselectId, int? need}) async {
    emit(state.copyWith(loadStatus: TopupLoadStatus.loading));
    try {
      final packages = await _repository.getPackages();
      if (isClosed) return;
      final ids = packages.map((p) => p.id).toSet();
      final popular = packages.where((p) => p.popular).map((p) => p.id);
      final enough = need == null
          ? const <String>[]
          : (packages.where((p) => p.totalCredits >= need).toList()
                  ..sort((a, b) => a.priceVnd.compareTo(b.priceVnd)))
                .map((p) => p.id);
      emit(
        state.copyWith(
          loadStatus: TopupLoadStatus.ready,
          packages: packages,
          selectedId: ids.contains(preselectId)
              ? preselectId
              : enough.isNotEmpty
              ? enough.first
              : (popular.isNotEmpty
                    ? popular.first
                    : (packages.isEmpty ? null : packages.first.id)),
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(loadStatus: TopupLoadStatus.failure));
    }
  }

  /// Mở thẳng đơn [orderId] đã tạo ở nơi khác (VD trả gói Business bằng QR):
  /// đơn còn chờ thì vào bước chuyển khoản và hỏi trạng thái, không thì kết quả
  Future<void> resume(String orderId) async {
    _resumeId = orderId;
    emit(state.copyWith(loadStatus: TopupLoadStatus.loading, fixedOrder: true));
    try {
      final order = await _repository.getTopup(orderId);
      if (isClosed) return;
      final pending = order.status == TopupStatus.pending;
      emit(
        state.copyWith(
          loadStatus: TopupLoadStatus.ready,
          order: order,
          step: pending ? TopupStep.pay : TopupStep.result,
        ),
      );
      if (pending) _startPolling();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(loadStatus: TopupLoadStatus.failure));
    }
  }

  void selectPackage(String id) => emit(state.copyWith(selectedId: id));

  void toggleAgreed() => emit(state.copyWith(agreed: !state.agreed));

  void next() {
    if (state.step == TopupStep.choose && state.selected != null) {
      emit(state.copyWith(step: TopupStep.confirm));
    }
  }

  /// Lùi một bước. Trả false khi đang ở bước đầu hoặc kết quả (để trang đóng).
  /// Đang trả tiền thì lùi về xác nhận và huỷ đơn chưa trả trên máy chủ, để
  /// không dồn đơn chờ (mỗi người tối đa 3 đơn).
  bool back() {
    switch (state.step) {
      case TopupStep.confirm:
        emit(state.copyWith(step: TopupStep.choose));
        return true;
      case TopupStep.pay:
        _stopPolling();
        _abandon(state.order);
        // Đơn mở sẵn không có bước xác nhận để lùi về: đóng trang
        if (state.fixedOrder) return false;
        emit(state.copyWith(step: TopupStep.confirm, clearOrder: true));
        return true;
      case TopupStep.choose:
      case TopupStep.result:
        return false;
    }
  }

  /// Tạo đơn nạp rồi sang bước trả tiền
  Future<void> pay() async {
    if (!state.agreed) return;
    await _create();
  }

  /// Mã QR hết hạn: tạo đơn mới cùng gói, cùng cách trả. Đơn cũ đã hết hạn nên
  /// không cần huỷ. Đơn mở sẵn (trả gói) do trang gọi tạo lại, không qua đây.
  Future<void> renew() async {
    if (state.fixedOrder || state.step != TopupStep.pay) return;
    await _create();
  }

  Future<void> _create() async {
    final pack = state.selected;
    if (pack == null || state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      final order = await _repository.createTopup(pack.id, state.method);
      if (isClosed) return;
      emit(state.copyWith(busy: false, order: order, step: TopupStep.pay));
      _startPolling();
    } on CreditException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, errorCode: error.code ?? ''));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, errorCode: ''));
    }
  }

  /// Giả lập kết quả thanh toán trong sandbox
  Future<void> simulate({required bool success}) =>
      _act((id) => _repository.simulate(id, success: success));

  /// Huỷ đơn đang chờ trả
  Future<void> cancel() => _act((id) async {
    await _repository.cancelTopup(id);
    return _repository.getTopup(id);
  });

  /// Hỏi lại trạng thái đơn (nút "Kiểm tra lại" hoặc người dùng báo đã chuyển)
  Future<void> refresh() => _act(_repository.getTopup);

  /// Gọi API với đơn hiện tại rồi sang bước kết quả
  Future<void> _act(Future<CreditTopupModel> Function(String id) call) async {
    final order = state.order;
    if (order == null || state.busy) return;
    emit(state.copyWith(busy: true));
    try {
      final updated = await call(order.id);
      if (isClosed) return;
      _stopPolling();
      emit(state.copyWith(busy: false, order: updated, step: TopupStep.result));
    } on CreditException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, errorCode: error.code ?? ''));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(busy: false, errorCode: ''));
    }
  }

  /// Thử lại sau khi thất bại: về bước xác nhận với cùng gói và cách trả
  void retry() {
    _stopPolling();
    emit(state.copyWith(step: TopupStep.confirm, clearOrder: true));
  }

  /// Huỷ đơn đang chờ khi người dùng bỏ ngang. Lỗi thì thôi: đơn tự hết hạn
  /// sau 15 phút, và máy chủ từ chối huỷ đơn đã xác nhận thanh toán.
  void _abandon(CreditTopupModel? order) {
    if (order == null || order.status != TopupStatus.pending) return;
    _repository.cancelTopup(order.id).ignore();
  }

  void _startPolling() {
    _stopPolling();
    _poll = Timer.periodic(pollInterval, (_) => _pollOnce());
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  /// Kiểm tra ngay khi người dùng quay lại ứng dụng sau khi chuyển khoản
  Future<void> checkNow() => _pollOnce();

  /// Hỏi lặng lẽ; đơn đã trả, huỷ hoặc thất bại thì sang kết quả. Đơn hết hạn
  /// thì ở lại màn QR (báo hết hạn, cho tạo mã mới) và thôi hỏi; quay lại app
  /// vẫn hỏi một lần, vì tiền chuyển muộn vẫn được ghi nhận.
  Future<void> _pollOnce() async {
    final order = state.order;
    if (order == null || state.busy || state.step != TopupStep.pay) {
      _stopPolling();
      return;
    }
    try {
      final updated = await _repository.getTopup(order.id);
      if (isClosed || state.order?.id != updated.id) return;
      if (updated.status == TopupStatus.expired) {
        _stopPolling();
        emit(state.copyWith(order: updated));
      } else if (updated.status != TopupStatus.pending) {
        _stopPolling();
        emit(state.copyWith(order: updated, step: TopupStep.result));
      }
    } catch (_) {
      // Lỗi mạng tạm thời: lần sau hỏi lại
    }
  }

  @override
  Future<void> close() {
    _stopPolling();
    if (state.step == TopupStep.pay) _abandon(state.order);
    return super.close();
  }
}
