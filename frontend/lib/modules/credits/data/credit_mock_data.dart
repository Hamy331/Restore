/// Dữ liệu mẫu ví xu, cùng cấu trúc JSON với API `/credits/*`.
/// Chỉ dùng trong test và khi bật USE_MOCK_DATA.
class CreditMockData {
  CreditMockData._();

  static const List<Map<String, dynamic>> packages = [
    // 1 xu = 1 đ, không có xu tặng
    {'id': 'p20', 'priceVnd': 20000, 'credits': 20000, 'bonusCredits': 0},
    {'id': 'p50', 'priceVnd': 50000, 'credits': 50000, 'bonusCredits': 0},
    {
      'id': 'p100',
      'priceVnd': 100000,
      'credits': 100000,
      'bonusCredits': 0,
      'popular': true,
    },
    {'id': 'p200', 'priceVnd': 200000, 'credits': 200000, 'bonusCredits': 0},
    {'id': 'p500', 'priceVnd': 500000, 'credits': 500000, 'bonusCredits': 0},
  ];

  /// Sổ cái ban đầu: 95.000 xu nạp + 30.000 xu tặng, mới trước (1 xu = 1 đ)
  static List<Map<String, dynamic>> transactions(DateTime now) => [
    {
      'id': 't5',
      'type': 'SPEND',
      'bucket': 'BONUS',
      'amount': -5000,
      'note': 'Đẩy tin · Honda Vision 2021',
      'createdAt': now.subtract(const Duration(days: 4)).toIso8601String(),
    },
    {
      'id': 't4',
      'type': 'TOPUP',
      'bucket': 'PAID',
      'amount': 100000,
      'createdAt': now.subtract(const Duration(days: 7)).toIso8601String(),
      'topupOrder': {
        'code': 'RS8F2K1X',
        'method': 'VIETQR',
        'amountVnd': 100000,
      },
    },
    {
      'id': 't3',
      'type': 'BONUS',
      'bucket': 'BONUS',
      'amount': 10000,
      'createdAt': now.subtract(const Duration(days: 7)).toIso8601String(),
      'expiresAt': now.add(const Duration(days: 83)).toIso8601String(),
      'topupOrder': {
        'code': 'RS8F2K1X',
        'method': 'VIETQR',
        'amountVnd': 100000,
      },
    },
    {
      'id': 't2',
      'type': 'REFUND',
      'bucket': 'BONUS',
      'amount': 25000,
      'note': 'Tin bị từ chối: sai chuyên mục',
      'createdAt': now.subtract(const Duration(days: 9)).toIso8601String(),
      'expiresAt': now.add(const Duration(days: 81)).toIso8601String(),
    },
    {
      'id': 't1',
      'type': 'SPEND',
      'bucket': 'PAID',
      'amount': -5000,
      'note': 'Đăng tin vượt hạn mức',
      'createdAt': now.subtract(const Duration(days: 12)).toIso8601String(),
    },
  ];
}
