// Dữ liệu giả cho test: tách từ lib/features/credits/repositories/credit_repository.dart
import 'package:restore/data/models/credit_package_model.dart';
import 'package:restore/data/models/credit_topup_model.dart';
import 'package:restore/data/models/credit_transaction_model.dart';
import 'package:restore/data/models/enums/credit_enums.dart';
import 'credit_mock_data.dart';
import 'package:restore/features/credits/models/credit_history_filter.dart';
import 'package:restore/features/credits/models/credit_wallet.dart';
import 'package:restore/features/credits/repositories/credit_repository.dart';
import 'package:restore/shared/models/paged_result.dart';

/// Dữ liệu mẫu giữ trong bộ nhớ (còn nguyên khi mở lại trang)
class MockCreditRepository implements CreditRepository {
  MockCreditRepository({this.latency = const Duration(milliseconds: 300)});

  final Duration latency;

  static List<Map<String, dynamic>>? _transactions;
  static final Map<String, Map<String, dynamic>> _orders = {};
  static int _nextId = 1;

  /// Xoá dữ liệu đã đổi (dùng trong test)
  static void reset() {
    _transactions = null;
    _orders.clear();
    _nextId = 1;
  }

  List<Map<String, dynamic>> get _ledger =>
      _transactions ??= CreditMockData.transactions(DateTime.now());

  Future<void> _wait() => Future<void>.delayed(latency);

  @override
  Future<CreditWallet> getWallet() async {
    await _wait();
    final total = _ledger.fold<int>(
      0,
      (sum, row) => sum + (row['amount'] as int),
    );
    return CreditWallet(available: total < 0 ? 0 : total);
  }

  @override
  Future<List<CreditPackageModel>> getPackages() async {
    await _wait();
    return [
      for (final json in CreditMockData.packages)
        CreditPackageModel.fromJson(json),
    ];
  }

  static const _filterTypes = {
    CreditHistoryFilter.topup: {'TOPUP'},
    CreditHistoryFilter.spend: {'SPEND', 'EXPIRE'},
    CreditHistoryFilter.refund: {'REFUND'},
  };

  @override
  Future<PagedResult<CreditTransactionModel>> getTransactions({
    int page = 1,
    int limit = CreditRepository.pageSize,
    CreditHistoryFilter filter = CreditHistoryFilter.all,
  }) async {
    await _wait();
    final types = _filterTypes[filter];
    final rows = [
      for (final row in _ledger)
        if (types == null || types.contains(row['type'])) row,
    ];
    final start = (page - 1) * limit;
    final slice = rows.skip(start).take(limit);
    return PagedResult(
      items: [for (final row in slice) CreditTransactionModel.fromJson(row)],
      page: page,
      hasMore: start + limit < rows.length,
      totalItems: rows.length,
    );
  }

  @override
  Future<CreditTopupModel> createTopup(
    String packageId,
    CreditPayMethod method,
  ) async {
    await _wait();
    final pack = CreditMockData.packages.firstWhere(
      (p) => p['id'] == packageId,
      orElse: () => throw const CreditException('CREDIT_PACKAGE_NOT_FOUND'),
    );
    final id = 'mock-${_nextId++}';
    final code = 'RSMOCK${_nextId.toString().padLeft(2, '0')}';
    final order = {
      'id': id,
      'code': code,
      'status': 'PENDING',
      'method': method.apiValue,
      'amountVnd': pack['priceVnd'],
      'credits': pack['credits'],
      'expiresAt': DateTime.now()
          .add(const Duration(minutes: 15))
          .toIso8601String(),
      'payment': {
        'sandbox': true,
        // Bản mock không có trang VNPAY thật: trả bằng nút giả lập
        'vnpay': null,
      },
    };
    _orders[id] = order;
    return CreditTopupModel.fromJson(order);
  }

  Map<String, dynamic> _order(String id) =>
      _orders[id] ?? (throw const CreditException('TOPUP_NOT_FOUND'));

  @override
  Future<CreditTopupModel> getTopup(String id) async {
    await _wait();
    return CreditTopupModel.fromJson(_order(id));
  }

  @override
  Future<void> cancelTopup(String id) async {
    await _wait();
    final order = _order(id);
    if (order['status'] != 'PENDING') {
      throw const CreditException('TOPUP_NOT_PENDING');
    }
    order['status'] = 'FAILED';
  }

  @override
  Future<CreditTopupModel> simulate(String id, {required bool success}) async {
    if (!success) {
      await cancelTopup(id);
      return CreditTopupModel.fromJson(_order(id));
    }
    await _wait();
    final order = _order(id);
    if (order['status'] != 'PENDING') {
      throw const CreditException('TOPUP_NOT_PENDING');
    }
    final now = DateTime.now();
    order['status'] = 'PAID';
    order['paidAt'] = now.toIso8601String();
    final topup = {
      'code': order['code'],
      'method': order['method'],
      'amountVnd': order['amountVnd'],
    };
    _ledger.insert(0, {
      'id': '${id}t',
      'type': 'TOPUP',
      'amount': order['credits'],
      'createdAt': now.toIso8601String(),
      'topupOrder': topup,
    });
    return CreditTopupModel.fromJson(order);
  }
}
