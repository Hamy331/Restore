/// Dữ liệu mẫu ví xu, cùng cấu trúc JSON với API `/credits/*`.
/// Chỉ dùng trong test và khi bật USE_MOCK_DATA.
class CreditMockData {
  CreditMockData._();

  static const List<Map<String, dynamic>> packages = [
    // 1 xu = 1 đ
    {'id': 'p20', 'priceVnd': 20000, 'credits': 20000},
    {'id': 'p50', 'priceVnd': 50000, 'credits': 50000},
    {'id': 'p100', 'priceVnd': 100000, 'credits': 100000, 'popular': true},
    {'id': 'p200', 'priceVnd': 200000, 'credits': 200000},
    {'id': 'p500', 'priceVnd': 500000, 'credits': 500000},
  ];

  /// Sổ cái ban đầu: còn 115.000 xu, mới trước (1 xu = 1 đ)
  static List<Map<String, dynamic>> transactions(DateTime now) => [
    {
      'id': 't5',
      'type': 'SPEND',
      'amount': -5000,
      'note': 'Đẩy tin · Honda Vision 2021',
      'createdAt': now.subtract(const Duration(days: 4)).toIso8601String(),
    },
    {
      'id': 't4',
      'type': 'TOPUP',
      'amount': 100000,
      'createdAt': now.subtract(const Duration(days: 7)).toIso8601String(),
      'topupOrder': {
        'code': 'RS8F2K1X',
        'method': 'VNPAY',
        'amountVnd': 100000,
      },
    },
    {
      'id': 't2',
      'type': 'REFUND',
      'amount': 25000,
      'note': 'Tin bị từ chối: sai chuyên mục',
      'createdAt': now.subtract(const Duration(days: 9)).toIso8601String(),
    },
    {
      'id': 't1',
      'type': 'SPEND',
      'amount': -5000,
      'note': 'Đăng tin vượt hạn mức',
      'createdAt': now.subtract(const Duration(days: 12)).toIso8601String(),
    },
  ];
}
