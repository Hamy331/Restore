/// Dữ liệu mẫu cùng cấu trúc API; giá thật luôn được đọc từ backend.
class PostingQuotaMockData {
  PostingQuotaMockData._();

  static const int walletAvailable = 125;

  static final List<Map<String, dynamic>> groups = [
    _group(
      'vehicles-main',
      'Ô tô · Xe máy · Xe tải và phương tiện khác',
      'vehicles',
      1,
      ['o-to', 'xe-may', 'xe-tai', 'phuong-tien-khac'],
    ),
    _group('bicycles', 'Xe đạp', 'vehicles', 5, ['xe-dap']),
    _group('car-parts', 'Phụ tùng ô tô', 'vehicles', 25, [
      'phu-tung-xe:part_type=car',
    ], used: 2),
    _group(
      'other-vehicle-parts',
      'Phụ tùng xe máy · Phụ tùng xe còn lại',
      'vehicles',
      12,
      ['phu-tung-xe'],
      cycleMonths: 3,
    ),
    _group('phones', 'Điện thoại · Máy tính bảng · Thiết bị đeo', 'phone', 2, [
      'dien-thoai',
      'may-tinh-bang',
      'thiet-bi-deo',
    ], used: 2),
    _group(
      'computers',
      'Laptop · Máy tính để bàn · Phụ kiện và linh kiện',
      'electronics',
      15,
      ['laptop', 'may-tinh-de-ban', 'phu-kien', 'linh-kien'],
    ),
    _group(
      'media-appliances',
      'Máy ảnh và máy quay · Tivi và âm thanh · Điện lạnh',
      'electronics',
      10,
      ['may-anh', 'tivi-am-thanh', 'tu-lanh', 'may-lanh', 'may-giat'],
    ),
    _group('live-pets', 'Thú cưng sống', 'pets', 2, [
      'ga',
      'cho',
      'chim',
      'meo',
      'thu-cung-khac',
    ]),
    _group(
      'instruments-equipment',
      'Nhạc cụ · Đồ chuyên dụng và giống nuôi trồng',
      'other',
      5,
      ['nhac-cu', 'do-chuyen-dung'],
    ),
    _group(
      'home-accessories',
      'Nội thất và cây cảnh · Đồng hồ, nước hoa và phụ kiện thời trang',
      'home',
      10,
      [
        'ban-ghe',
        'tu-ke',
        'giuong-nem',
        'bep-do-dien',
        'dung-cu-bep',
        'quat',
        'den',
        'cay-canh-trang-tri',
        'thiet-bi-ve-sinh',
        'gia-dung-khac',
        'dong-ho',
        'nuoc-hoa',
        'phu-kien-thoi-trang',
      ],
    ),
    _group(
      'office-gaming-pet-supplies',
      'Đồ dùng văn phòng · Thiết bị chơi game · Phụ kiện, thức ăn và dịch vụ thú cưng',
      'other',
      15,
      ['do-dung-van-phong', 'thiet-bi-game', 'phu-kien-thuc-an'],
    ),
    _group(
      'hobbies-fashion',
      'Sách · Thể thao · Sưu tầm · Sở thích khác · Quần áo · Giày dép · Túi xách · Mẹ và bé',
      'fashion',
      20,
      [
        'sach',
        'the-thao-da-ngoai',
        'do-suu-tam',
        'so-thich-khac',
        'quan-ao',
        'giay-dep',
        'tui-xach',
        'me-va-be',
      ],
    ),
  ];

  static Map<String, dynamic> _group(
    String id,
    String name,
    String categoryId,
    int baseLimit,
    List<String> members, {
    int cycleMonths = 1,
    int used = 0,
  }) => {
    'groupId': id,
    'name': name,
    'categoryId': categoryId,
    'baseLimit': baseLimit,
    'cycleMonths': cycleMonths,
    'used': used,
    'members': [
      for (final raw in members)
        {
          'subcategoryId': raw.split(':').first,
          'attributeKey': raw.contains(':')
              ? raw.split(':')[1].split('=').first
              : '',
          'attributeValue': raw.contains('=') ? raw.split('=').last : '',
        },
    ],
  };

  /// Kỳ cấp lượt theo giờ Việt Nam; không dùng múi giờ của máy chạy thử.
  static Map<String, String> cycle(DateTime now, int months) {
    final local = now.toUtc().add(const Duration(hours: 7));
    final month = ((local.month - 1) ~/ months) * months + 1;
    return {
      'cycleStartsAt': DateTime.utc(
        local.year,
        month,
      ).subtract(const Duration(hours: 7)).toIso8601String(),
      'cycleEndsAt': DateTime.utc(
        local.year,
        month + months,
      ).subtract(const Duration(hours: 7)).toIso8601String(),
    };
  }

  static Map<String, dynamic> get quota => {
    'tier': 'PERSONAL',
    'accountType': 'personal',
    'quotaMultiplierPercent': 100,
    'defaultLimit': 1,
    'displayDays': 45,
    'businessLimit': 30,
    'wallet': {'available': walletAvailable},
    'boost': {'freePerMonth': 0, 'freeLeft': 0, 'discountPercent': 0},
    'display': {
      'packs': const [
        {'days': 30, 'discountPercent': 0},
        {'days': 60, 'discountPercent': 10},
      ],
      'freeDaysPercent': 100,
      'extendDiscountPercent': 0,
      'autoExtend': false,
      'maxStartDelayDays': 14,
    },
    'categories': [
      _category(
        'vehicles',
        ['vehicles-main', 'bicycles', 'car-parts', 'other-vehicle-parts'],
        30,
        180,
        20,
        15000,
        27000,
      ),
      _category('phone', ['phones'], 45, 180, 13, 12000, 21000),
      _category(
        'electronics',
        ['phones', 'computers', 'media-appliances'],
        45,
        180,
        13,
        12000,
        21000,
      ),
      _category('appliances', ['media-appliances'], 45, 180, 13, 12000, 21000),
      _category(
        'pets',
        ['live-pets', 'office-gaming-pet-supplies'],
        45,
        120,
        9,
        6000,
        10000,
      ),
      _category('home', ['home-accessories'], 45, 120, 9, 6000, 10000),
      _category(
        'fashion',
        ['home-accessories', 'hobbies-fashion'],
        45,
        120,
        9,
        6000,
        10000,
      ),
      _category('sports', ['hobbies-fashion'], 45, 120, 9, 6000, 10000),
      _category('books', ['hobbies-fashion'], 45, 120, 9, 6000, 10000),
      _category(
        'other',
        [
          'instruments-equipment',
          'office-gaming-pet-supplies',
          'hobbies-fashion',
        ],
        45,
        120,
        9,
        6000,
        10000,
      ),
    ],
    'groups': [
      for (final group in groups)
        {
          ...group,
          ...cycle(DateTime.now(), group['cycleMonths'] as int),
          'limit': group['baseLimit'],
          'freeAvailable': (group['used'] as int) < (group['baseLimit'] as int),
          'extraCredits': _extraCredits(group['categoryId'] as String),
        },
    ],
  };

  static int _extraCredits(String categoryId) => switch (categoryId) {
    'vehicles' => 20,
    'phone' || 'electronics' || 'appliances' => 13,
    _ => 9,
  };

  static Map<String, dynamic> _category(
    String id,
    List<String> groupIds,
    int displayDays,
    int maxDisplayDays,
    int extraCredits,
    int vnd30,
    int vnd60,
  ) => {
    'categoryId': id,
    'used': 0,
    'limit': 0,
    'groupIds': groupIds,
    'extraCredits': extraCredits,
    'displayDays': displayDays,
    'maxDisplayDays': maxDisplayDays,
    'dayPackCredits': vnd30 ~/ 1000,
    'dayPacks': [
      {'days': 30, 'vnd': vnd30, 'discountPercent': 0},
      {
        'days': 60,
        'vnd': vnd60,
        'discountPercent': ((1 - vnd60 / (vnd30 * 2)) * 100).round(),
      },
    ],
    'extendCredits': vnd30 ~/ 1000,
    'boostCredits': extraCredits,
    'freeAvailable': true,
  };
}
