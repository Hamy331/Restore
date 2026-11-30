import 'package:equatable/equatable.dart';
import 'package:restore/shared/models/localized_text.dart';
import 'display_pricing.dart';
import 'listing_enums.dart';

/// Lý do hết lượt; TOTAL và RECENT chỉ còn để đọc API cũ.
enum PostingQuotaBlock {
  /// Chuyên mục đã đủ số tin miễn phí
  category,

  /// Hạn mức tổng của API cũ.
  total,

  /// Cửa sổ đăng lại của API cũ.
  recent;

  static PostingQuotaBlock? fromApi(Object? value) => switch (value) {
    'CATEGORY' => category,
    'TOTAL' => total,
    'RECENT' => recent,
    _ => null,
  };
}

/// Giá dịch vụ theo chuyên mục và lượt đăng của nhóm đang chọn.
/// Một lần gửi đăng miễn phí dùng một lượt trong kỳ; ẩn hay bán tin không
/// trả lượt. Tin bị từ chối hoặc tin trả xu không chiếm lượt.
class CategoryPostingQuota extends Equatable {
  final String categoryId;
  final int used;
  final int limit;

  /// Giá (xu) một tin vượt hạn mức; null = gói không cho trả xu
  final int? extraCredits;

  /// Lý do hết suất miễn phí, null = còn suất
  final PostingQuotaBlock? blockedBy;

  /// Số ngày hiển thị miễn phí của chuyên mục theo gói
  final int displayDays;

  /// Thời gian hiển thị tối đa (ngày, tính từ hôm nay)
  final int maxDisplayDays;

  /// Giá (xu) cho 30 ngày hiển thị thêm, trước khi giảm theo mốc và gói
  final int dayPackCredits;

  /// Giá (xu) mốc 30 ngày thêm, đã giảm theo gói
  final int? extendCredits;

  /// Giá (xu) một lần đẩy tin, đã giảm theo gói
  final int? boostCredits;
  final List<DisplayDayPack> dayPacks;
  final List<String> groupIds;
  final String? groupId;
  final String? groupName;

  /// Tên nhóm theo ngôn ngữ (vi do admin đặt, en ghép từ danh mục)
  final LocalizedText? groupNames;
  final int? cycleMonths;
  final DateTime? cycleStartsAt;
  final DateTime? cycleEndsAt;
  final bool? freeAvailable;

  /// Tên nhóm theo ngôn ngữ [languageCode]; API cũ chỉ có tên tiếng Việt
  String? groupLabel(String languageCode) =>
      groupNames?.resolve(languageCode.split(RegExp(r'[_-]')).first) ??
      groupName;

  const CategoryPostingQuota({
    required this.categoryId,
    required this.used,
    required this.limit,
    this.extraCredits,
    this.blockedBy,
    this.displayDays = 60,
    int? maxDisplayDays,
    this.dayPackCredits = 0,
    this.extendCredits,
    this.boostCredits,
    this.dayPacks = const [],
    this.groupIds = const [],
    this.groupId,
    this.groupName,
    this.groupNames,
    this.cycleMonths,
    this.cycleStartsAt,
    this.cycleEndsAt,
    this.freeAvailable,
  }) : maxDisplayDays = maxDisplayDays ?? displayDays;

  int get remaining => (limit - used).clamp(0, limit);

  /// Không còn suất miễn phí (do chuyên mục, tổng tài khoản hoặc đăng lại nhiều)
  bool get isFull => freeAvailable == null
      ? blockedBy != null || used >= limit
      : !freeAvailable!;

  /// Còn đúng một suất: nhắc người bán trước khi chạm giới hạn
  bool get isAlmostFull => !isFull && remaining == 1;

  /// Hết suất nhưng được đăng tiếp bằng xu
  bool get canPayWithCredits => extraCredits != null && extraCredits! > 0;

  factory CategoryPostingQuota.fromJson(Map<String, dynamic> json) {
    final used = (json['used'] as num?)?.toInt() ?? 0;
    final limit = (json['limit'] as num).toInt();
    final free = json['freeAvailable'];
    final displayDays = (json['displayDays'] as num?)?.toInt() ?? 60;
    return CategoryPostingQuota(
      categoryId: '${json['categoryId']}',
      used: used,
      limit: limit,
      extraCredits: (json['extraCredits'] as num?)?.toInt(),
      displayDays: displayDays,
      maxDisplayDays:
          (json['maxDisplayDays'] as num?)?.toInt() ?? displayDays * 2,
      dayPackCredits: (json['dayPackCredits'] as num?)?.toInt() ?? 0,
      extendCredits: (json['extendCredits'] as num?)?.toInt(),
      boostCredits: (json['boostCredits'] as num?)?.toInt(),
      dayPacks: [
        for (final item in json['dayPacks'] as List? ?? const [])
          DisplayDayPack.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      groupIds: [for (final id in json['groupIds'] as List? ?? const []) '$id'],
      groupId: json['groupId'] as String?,
      groupName: json['groupName'] as String?,
      cycleMonths: (json['cycleMonths'] as num?)?.toInt(),
      cycleStartsAt: _date(json['cycleStartsAt']),
      cycleEndsAt: _date(json['cycleEndsAt']),
      freeAvailable: free is bool ? free : null,
      blockedBy:
          PostingQuotaBlock.fromApi(json['blockedBy']) ??
          (free == false || (free == null && used >= limit)
              ? PostingQuotaBlock.category
              : null),
    );
  }

  @override
  List<Object?> get props => [
    categoryId,
    used,
    limit,
    extraCredits,
    blockedBy,
    displayDays,
    maxDisplayDays,
    dayPackCredits,
    extendCredits,
    boostCredits,
    dayPacks,
    groupIds,
    groupId,
    groupName,
    groupNames,
    cycleMonths,
    cycleStartsAt,
    cycleEndsAt,
    freeAvailable,
  ];
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

String? _attributeValue(Object? value) => switch (value) {
  String text => text,
  num number =>
    number == number.truncateToDouble() ? '${number.toInt()}' : '$number',
  _ => null,
};

/// Dòng quy tắc của một nhóm; dòng có thuộc tính được ưu tiên hơn dòng chung.
class QuotaGroupMember extends Equatable {
  final String subcategoryId;
  final String attributeKey;
  final String attributeValue;

  const QuotaGroupMember({
    required this.subcategoryId,
    this.attributeKey = '',
    this.attributeValue = '',
  });

  factory QuotaGroupMember.fromJson(Map<String, dynamic> json) =>
      QuotaGroupMember(
        subcategoryId: '${json['subcategoryId']}',
        attributeKey: json['attributeKey'] as String? ?? '',
        attributeValue: json['attributeValue'] as String? ?? '',
      );

  @override
  List<Object?> get props => [subcategoryId, attributeKey, attributeValue];
}

/// Lượt đăng được cấp theo tháng hoặc quý; các mốc thời gian lấy từ API.
class GroupPostingQuota extends Equatable {
  final String groupId;
  final String name;

  /// Tên theo ngôn ngữ; thiếu bản dịch thì dùng [name]
  final LocalizedText? names;
  final String? categoryId;
  final int cycleMonths;
  final int used;
  final int limit;
  final DateTime? cycleStartsAt;
  final DateTime? cycleEndsAt;
  final bool freeAvailable;
  final int? extraCredits;
  final List<QuotaGroupMember> members;

  const GroupPostingQuota({
    required this.groupId,
    required this.name,
    this.names,
    this.categoryId,
    this.cycleMonths = 1,
    required this.used,
    required this.limit,
    this.cycleStartsAt,
    this.cycleEndsAt,
    required this.freeAvailable,
    this.extraCredits,
    this.members = const [],
  });

  int get remaining => (limit - used).clamp(0, limit);
  bool get isFull => !freeAvailable;

  /// Ngày cấp lại theo giờ Việt Nam, không phụ thuộc múi giờ của thiết bị.
  DateTime? get renewalDate =>
      cycleEndsAt?.toUtc().add(const Duration(hours: 7));

  factory GroupPostingQuota.fromJson(Map<String, dynamic> json) {
    final used = (json['used'] as num?)?.toInt() ?? 0;
    final limit = (json['limit'] as num?)?.toInt() ?? 0;
    return GroupPostingQuota(
      groupId: '${json['groupId']}',
      name: '${json['name'] ?? json['groupName'] ?? ''}',
      names: json['names'] is Map
          ? LocalizedText.fromJson(json['names'])
          : null,
      categoryId: json['categoryId'] as String?,
      cycleMonths: (json['cycleMonths'] as num?)?.toInt() ?? 1,
      used: used,
      limit: limit,
      cycleStartsAt: _date(json['cycleStartsAt']),
      cycleEndsAt: _date(json['cycleEndsAt']),
      freeAvailable: json['freeAvailable'] as bool? ?? used < limit,
      extraCredits: (json['extraCredits'] as num?)?.toInt(),
      members: [
        for (final member in json['members'] as List? ?? const [])
          QuotaGroupMember.fromJson(Map<String, dynamic>.from(member as Map)),
      ],
    );
  }

  GroupPostingQuota withDetails(Map<String, dynamic> details) =>
      GroupPostingQuota(
        groupId: groupId,
        name: details['groupName'] as String? ?? name,
        names: names,
        categoryId: details['categoryId'] as String? ?? categoryId,
        cycleMonths: cycleMonths,
        used: (details['used'] as num?)?.toInt() ?? used,
        limit: (details['limit'] as num?)?.toInt() ?? limit,
        cycleStartsAt: cycleStartsAt,
        cycleEndsAt: _date(details['cycleEndsAt']) ?? cycleEndsAt,
        freeAvailable: false,
        extraCredits:
            (details['extraCredits'] as num?)?.toInt() ?? extraCredits,
        members: members,
      );

  GroupPostingQuota withMembers(List<QuotaGroupMember> value) =>
      GroupPostingQuota(
        groupId: groupId,
        name: name,
        names: names,
        categoryId: categoryId,
        cycleMonths: cycleMonths,
        used: used,
        limit: limit,
        cycleStartsAt: cycleStartsAt,
        cycleEndsAt: cycleEndsAt,
        freeAvailable: freeAvailable,
        extraCredits: extraCredits,
        members: value,
      );

  @override
  List<Object?> get props => [
    groupId,
    name,
    names,
    categoryId,
    cycleMonths,
    used,
    limit,
    cycleStartsAt,
    cycleEndsAt,
    freeAvailable,
    extraCredits,
    members,
  ];
}

/// Hạn mức đăng tin của tài khoản, nhận từ API `GET /listings/posting-quota`.
/// Giới hạn do backend quyết định theo loại tài khoản và từng chuyên mục,
/// app chỉ hiển thị và chặn sớm để người bán không mất công điền tin.
class PostingQuota extends Equatable {
  final SellerType accountType;

  /// Giới hạn mặc định cho chuyên mục không có cấu hình riêng
  final int defaultLimit;

  /// Số ngày một tin được hiển thị trước khi hết hạn
  final int displayDays;

  /// Trường giới thiệu hạn mức của API cũ.
  final int businessLimit;

  /// Tổng lượt các nhóm, chỉ dùng để tổng hợp, không chặn theo tổng.
  final int totalUsed;
  final int? totalLimit;

  /// Số xu đang có trong ví, để biết đủ trả cho tin vượt hạn mức không
  final int walletAvailable;
  final Map<String, CategoryPostingQuota> categories;
  final List<GroupPostingQuota> groups;
  final int quotaMultiplierPercent;

  /// Lượt đẩy tin miễn phí còn lại trong tháng / lượt tặng mỗi tháng của gói
  final int boostFreeLeft;
  final int boostFreePerMonth;

  /// Phần trăm giảm giá đẩy tin của gói (0 với Cá nhân)
  final int boostDiscountPercent;

  /// Cách tính giá ngày hiển thị và ưu đãi của gói.
  final DisplayPricing display;

  /// Gói Business ở backend: PERSONAL, BASIC, GROWING, PRO.
  final String tier;

  const PostingQuota({
    required this.accountType,
    required this.defaultLimit,
    required this.displayDays,
    required this.businessLimit,
    this.totalUsed = 0,
    this.totalLimit,
    this.walletAvailable = 0,
    this.categories = const {},
    this.groups = const [],
    this.quotaMultiplierPercent = 100,
    this.boostFreeLeft = 0,
    this.boostFreePerMonth = 0,
    this.boostDiscountPercent = 0,
    this.display = const DisplayPricing(),
    this.tier = 'PERSONAL',
  });

  CategoryPostingQuota forCategory(String categoryId) =>
      categories[categoryId] ??
      CategoryPostingQuota(
        categoryId: categoryId,
        used: 0,
        limit: defaultLimit,
        displayDays: displayDays,
      );

  /// Khớp như backend groupFor: thuộc tính khớp trước, rồi dòng chung.
  GroupPostingQuota? groupFor(
    String? subcategoryId, [
    Map<String, dynamic> attributes = const {},
  ]) {
    if (subcategoryId == null || subcategoryId.isEmpty) return null;
    GroupPostingQuota? general;
    for (final group in groups) {
      for (final member in group.members) {
        if (member.subcategoryId != subcategoryId) continue;
        if (member.attributeKey.isEmpty) {
          general ??= group;
        } else {
          final value = attributes[member.attributeKey];
          if (_attributeValue(value) == member.attributeValue) {
            return group;
          }
        }
      }
    }
    return general;
  }

  /// Chờ chọn thuộc tính trước khi chặn sớm, tránh dùng nhầm nhóm chung.
  bool needsAttributes(
    String? subcategoryId, [
    Map<String, dynamic> attributes = const {},
  ]) => groups.any(
    (group) => group.members.any((member) {
      if (member.subcategoryId != subcategoryId ||
          member.attributeKey.isEmpty) {
        return false;
      }
      final value = attributes[member.attributeKey];
      return value == null || value == '';
    }),
  );

  /// Dùng giá của chuyên mục và lượt của đúng nhóm mặt hàng.
  CategoryPostingQuota forListing(
    String categoryId, {
    String? subcategoryId,
    Map<String, dynamic> attributes = const {},
  }) {
    final category = forCategory(categoryId);
    if (groups.isEmpty) return category;
    final group = groupFor(subcategoryId, attributes);
    return CategoryPostingQuota(
      categoryId: categoryId,
      used: group?.used ?? 0,
      limit: group?.limit ?? 0,
      extraCredits: group?.extraCredits ?? category.extraCredits,
      blockedBy: group?.isFull == true ? PostingQuotaBlock.category : null,
      freeAvailable: group?.freeAvailable ?? true,
      displayDays: category.displayDays,
      maxDisplayDays: category.maxDisplayDays,
      dayPackCredits: category.dayPackCredits,
      extendCredits: category.extendCredits,
      boostCredits: category.boostCredits,
      dayPacks: category.dayPacks,
      groupIds: category.groupIds,
      groupId: group?.groupId,
      groupName: group?.name,
      groupNames: group?.names,
      cycleMonths: group?.cycleMonths,
      cycleStartsAt: group?.cycleStartsAt,
      cycleEndsAt: group?.cycleEndsAt,
    );
  }

  /// Lỗi đăng tin có thể mới hơn lần tải hạn mức; dùng số lượt và giá server trả.
  PostingQuota withLimitDetails(
    Map<String, dynamic> details, {
    String? subcategoryId,
    Map<String, dynamic> attributes = const {},
  }) {
    final groupId = details['groupId'] as String?;
    final categoryId = details['categoryId'] as String?;
    final updatedGroups = [...groups];
    if (groupId != null) {
      // Quy tắc trên server có thể đã đổi sau khi mở form. Chuyển dòng đang
      // khớp sang nhóm server báo, thay vì để dữ liệu cũ chọn lại nhóm khác.
      QuotaGroupMember? selectedMember;
      if (subcategoryId != null && subcategoryId.isNotEmpty) {
        final selected = groupFor(subcategoryId, attributes);
        for (final member in selected?.members ?? const <QuotaGroupMember>[]) {
          if (member.subcategoryId != subcategoryId) continue;
          if (member.attributeKey.isEmpty) {
            selectedMember ??= member;
          } else {
            final value = attributes[member.attributeKey];
            if (_attributeValue(value) == member.attributeValue) {
              selectedMember = member;
              break;
            }
          }
        }
        selectedMember ??= QuotaGroupMember(subcategoryId: subcategoryId);
        for (var i = 0; i < updatedGroups.length; i++) {
          final old = updatedGroups[i];
          if (old.groupId != groupId && old.members.contains(selectedMember)) {
            updatedGroups[i] = old.withMembers([
              for (final member in old.members)
                if (member != selectedMember) member,
            ]);
          }
        }
      }
      final index = updatedGroups.indexWhere(
        (group) => group.groupId == groupId,
      );
      var group = index >= 0
          ? updatedGroups[index]
          : GroupPostingQuota(
              groupId: groupId,
              name: details['groupName'] as String? ?? '',
              categoryId: categoryId,
              used: 0,
              limit: 0,
              freeAvailable: false,
            );
      if (selectedMember != null && !group.members.contains(selectedMember)) {
        group = group.withMembers([...group.members, selectedMember]);
      }
      if (index >= 0) {
        updatedGroups[index] = group.withDetails(details);
      } else {
        updatedGroups.add(group.withDetails(details));
      }
    }
    final updatedCategories = {...categories};
    if (categoryId != null && groupId == null) {
      final category = forCategory(categoryId);
      updatedCategories[categoryId] = CategoryPostingQuota(
        categoryId: categoryId,
        used: (details['used'] as num?)?.toInt() ?? category.used,
        limit: (details['limit'] as num?)?.toInt() ?? category.limit,
        extraCredits:
            (details['extraCredits'] as num?)?.toInt() ?? category.extraCredits,
        blockedBy:
            PostingQuotaBlock.fromApi(details['blockedBy']) ??
            PostingQuotaBlock.category,
        freeAvailable: false,
        displayDays: category.displayDays,
        maxDisplayDays: category.maxDisplayDays,
        dayPackCredits: category.dayPackCredits,
        extendCredits: category.extendCredits,
        boostCredits: category.boostCredits,
        dayPacks: category.dayPacks,
        groupIds: category.groupIds,
      );
    }
    return PostingQuota(
      accountType: accountType,
      defaultLimit: defaultLimit,
      displayDays: displayDays,
      businessLimit: businessLimit,
      totalUsed: (details['totalUsed'] as num?)?.toInt() ?? totalUsed,
      totalLimit: (details['totalLimit'] as num?)?.toInt() ?? totalLimit,
      walletAvailable:
          (details['available'] as num?)?.toInt() ?? walletAvailable,
      categories: updatedCategories,
      groups: updatedGroups,
      quotaMultiplierPercent: quotaMultiplierPercent,
      boostFreeLeft: boostFreeLeft,
      boostFreePerMonth: boostFreePerMonth,
      boostDiscountPercent: boostDiscountPercent,
      display: display,
      tier: tier,
    );
  }

  /// Giới hạn thấp nhất và cao nhất giữa các chuyên mục, để giới thiệu
  /// ngắn gọn kiểu "1 đến 3 tin mỗi chuyên mục"
  int get minLimit => groups.isEmpty
      ? categories.values.fold(
          defaultLimit,
          (min, item) => item.limit < min ? item.limit : min,
        )
      : groups.map((group) => group.limit).reduce((a, b) => a < b ? a : b);
  int get maxLimit => groups.isEmpty
      ? categories.values.fold(
          defaultLimit,
          (max, item) => item.limit > max ? item.limit : max,
        )
      : groups.map((group) => group.limit).reduce((a, b) => a > b ? a : b);

  /// Giá thấp nhất một tin vượt hạn mức, null khi không trả xu được
  int? get minExtraCredits {
    final prices =
        (groups.isEmpty
                ? categories.values.map((item) => item.extraCredits)
                : groups.map((item) => item.extraCredits))
            .whereType<int>()
            .where((price) => price > 0);
    return prices.isEmpty ? null : prices.reduce((a, b) => a < b ? a : b);
  }

  bool isFull(String categoryId) =>
      categoryId.isNotEmpty && forCategory(categoryId).isFull;

  factory PostingQuota.fromJson(Map<String, dynamic> json) {
    final categories = [
      for (final item in json['categories'] as List? ?? const [])
        CategoryPostingQuota.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    final total = json['total'] is Map ? json['total'] as Map : const {};
    final wallet = json['wallet'] is Map ? json['wallet'] as Map : const {};
    final boost = json['boost'] is Map ? json['boost'] as Map : const {};
    return PostingQuota(
      accountType: json['accountType'] == 'business'
          ? SellerType.business
          : SellerType.personal,
      defaultLimit: (json['defaultLimit'] as num?)?.toInt() ?? 0,
      displayDays: (json['displayDays'] as num?)?.toInt() ?? 60,
      businessLimit: (json['businessLimit'] as num?)?.toInt() ?? 30,
      totalUsed: (total['used'] as num?)?.toInt() ?? 0,
      totalLimit: (total['limit'] as num?)?.toInt(),
      walletAvailable: (wallet['available'] as num?)?.toInt() ?? 0,
      categories: {for (final item in categories) item.categoryId: item},
      groups: [
        for (final item in json['groups'] as List? ?? const [])
          GroupPostingQuota.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
      quotaMultiplierPercent:
          (json['quotaMultiplierPercent'] as num?)?.toInt() ?? 100,
      boostFreeLeft: (boost['freeLeft'] as num?)?.toInt() ?? 0,
      boostFreePerMonth: (boost['freePerMonth'] as num?)?.toInt() ?? 0,
      boostDiscountPercent: (boost['discountPercent'] as num?)?.toInt() ?? 0,
      display: DisplayPricing.fromJson(
        json['display'] is Map
            ? Map<String, dynamic>.from(json['display'] as Map)
            : null,
      ),
      tier: json['tier'] as String? ?? 'PERSONAL',
    );
  }

  @override
  List<Object?> get props => [
    accountType,
    defaultLimit,
    displayDays,
    businessLimit,
    totalUsed,
    totalLimit,
    walletAvailable,
    categories,
    groups,
    quotaMultiplierPercent,
    boostFreeLeft,
    boostFreePerMonth,
    boostDiscountPercent,
    display,
    tier,
  ];
}

/// Đăng tin vượt giới hạn của chuyên mục
class PostingLimitReachedException implements Exception {
  const PostingLimitReachedException({this.details = const {}});
  final Map<String, dynamic> details;

  /// Mã lỗi backend trả về cùng HTTP 409
  static const String code = 'POSTING_LIMIT_REACHED';

  /// Đồng ý trả xu nhưng ví không đủ
  static const String notEnoughCredits = 'NOT_ENOUGH_CREDITS';
}
