import '../../../core/network/media_url.dart';
import 'package:restore/data/models/partner_policy.dart';
import 'package:restore/data/models/running_poster_model.dart';
import 'package:equatable/equatable.dart';
import 'package:restore/data/models/administrative_unit_model.dart';
import 'package:restore/modules/location/models/address_info.dart';
import '../../professional/models/professional.dart';

/// Phần người bán của hồ sơ công khai (`storefront` trong `GET /users/:id`):
/// nhãn Professional / Đối tác, chính sách Đối tác, ảnh bìa (chỉ người bán
/// Professional), poster Đối tác đang chạy và số tin. Không có trang shop riêng.
class SellerStorefront extends Equatable {
  const SellerStorefront({
    this.tier = 'PERSONAL',
    this.isProfessional = false,
    this.isPartner = false,
    this.partnerPolicy,
    this.partnerSince,
    this.cover,
    this.posters = const [],
    this.listings = 0,
    this.sold = 0,
  });

  /// Gói Business đang dùng (PERSONAL | BASIC | GROWING | PRO), chỉ để tham khảo
  final String tier;
  final bool isProfessional, isPartner;
  final PartnerPolicy? partnerPolicy;
  final DateTime? partnerSince;

  /// Ảnh bìa trang cá nhân (null khi không còn Professional)
  final String? cover;

  /// Poster Đối tác đang chạy
  final List<RunningPosterModel> posters;
  final int listings, sold;

  factory SellerStorefront.fromJson(Map<String, dynamic> data) =>
      SellerStorefront(
        tier: data['tier'] as String? ?? 'PERSONAL',
        isProfessional: data['isProfessional'] == true,
        isPartner: data['isPartner'] == true,
        partnerPolicy: PartnerPolicy.fromJson(data['partnerPolicy']),
        partnerSince: DateTime.tryParse('${data['partnerSince'] ?? ''}'),
        cover: resolveMediaUrl(data['coverUrl'] as String?),
        posters: RunningPosterModel.listFromJson(data['posters']),
        listings: (data['listingCount'] as num?)?.toInt() ?? 0,
        sold: (data['soldCount'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [
    tier,
    isProfessional,
    isPartner,
    partnerPolicy,
    partnerSince,
    cover,
    posters,
    listings,
    sold,
  ];
}

class ProfileData extends Equatable {
  const ProfileData({
    required this.id,
    required this.fullName,
    required this.username,
    required this.followerCount,
    required this.followingCount,
    required this.ratingAverage,
    this.ratingCount = 0,
    this.avatarUrl,
    this.bio,
    this.email,
    this.phone,
    this.isFollowing = false,
    this.followingPartnerCount = 0,
    this.storefront = const SellerStorefront(),
    this.joined,
    this.lastActive,
    this.online = false,
    this.coverUrl,
    this.partnerState,
    this.professional,
    this.isProfessional = false,
    this.isPartner = false,
    this.canPost = false,
    this.phoneVerified = false,
    this.hasPassword = true,
    this.address,
  });
  final SellerStorefront storefront;

  /// Địa chỉ trong hồ sơ (chỉ có ở /users/me, chỉ chủ tài khoản thấy)
  final AddressInfo? address;

  /// Chỉ có ở /users/me: false khi tài khoản chỉ đăng nhập Google, chưa đặt
  /// mật khẩu (Sửa hồ sơ hiện "Đặt mật khẩu" thay vì "Đổi mật khẩu")
  final bool hasPassword;

  /// Đã xác minh số điện thoại bằng OTP (badge xác minh; hồ sơ công khai chỉ
  /// có cờ này, không có số)
  final bool phoneVerified;

  /// Ảnh bìa đã lưu (chỉ /users/me; hồ sơ công khai dùng [SellerStorefront.cover])
  final String? coverUrl;

  /// Chỉ có ở /users/me: NONE | PENDING | APPROVED | SUSPENDED | REJECTED | EXPIRED
  final String? partnerState;
  final ProfessionalAccess? professional;
  final bool isProfessional;
  final bool isPartner;
  final bool canPost;
  final DateTime? joined, lastActive;
  final bool online;
  final String id;
  final String fullName;
  final String username;
  final String? avatarUrl;
  final String? bio;
  final String? email;
  final String? phone;
  final int followerCount;
  final int followingCount;

  /// Số Đối tác đang theo dõi (tab "Đối tác" ở trang Đang theo dõi)
  final int followingPartnerCount;
  final double ratingAverage;
  final int ratingCount;

  /// Người đang xem có theo dõi hồ sơ này không (chỉ có ở hồ sơ công khai).
  final bool isFollowing;
  bool get followsSeller => isFollowing;

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    id: '${json['id'] ?? ''}',
    fullName: json['fullName'] as String? ?? '',
    username: json['username'] as String? ?? '',
    avatarUrl: resolveMediaUrl(json['avatarUrl'] as String?),
    bio: json['bio'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    followerCount: (json['followerCount'] as num?)?.toInt() ?? 0,
    followingCount: (json['followingCount'] as num?)?.toInt() ?? 0,
    ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 0,
    ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    storefront: SellerStorefront.fromJson(
      json['storefront'] as Map<String, dynamic>? ?? const {},
    ),
    joined: DateTime.tryParse('${json['createdAt']}'),
    lastActive: DateTime.tryParse('${json['presence']?['lastActiveAt']}'),
    online: json['presence']?['isOnline'] == true,
    isFollowing: json['isFollowing'] == true,
    followingPartnerCount:
        (json['followingPartnerCount'] as num?)?.toInt() ?? 0,
    coverUrl: resolveMediaUrl(
      (json['coverUrl'] ?? json['storefront']?['coverUrl']) as String?,
    ),
    partnerState: json['partnerState'] as String?,
    professional: json['professional'] is Map
        ? ProfessionalAccess.fromJson(
            Map<String, dynamic>.from(json['professional'] as Map),
          )
        : null,
    isProfessional: json['isProfessional'] == true,
    isPartner: json['isPartner'] == true,
    canPost: json['canPost'] == true,
    phoneVerified: json['phoneVerified'] == true,
    hasPassword: json['hasPassword'] != false,
    address: profileAddressFromJson(json['address']),
  );

  ProfileData copyWith({
    String? fullName,
    String? username,
    String? bio,
    String? email,
    String? phone,
    String? avatarUrl,
    bool clearAvatar = false,
    String? coverUrl,
    bool clearCover = false,
    bool clearPhone = false,
    SellerStorefront? storefront,
    int? followerCount,
    bool? isFollowing,
    bool? phoneVerified,
    bool? hasPassword,
    AddressInfo? address,
    bool clearAddress = false,
  }) => ProfileData(
    storefront: storefront ?? this.storefront,
    joined: joined,
    lastActive: lastActive,
    online: online,
    id: id,
    fullName: fullName ?? this.fullName,
    username: username ?? this.username,
    bio: bio ?? this.bio,
    email: email ?? this.email,
    phone: clearPhone ? null : phone ?? this.phone,
    avatarUrl: clearAvatar ? null : avatarUrl ?? this.avatarUrl,
    followerCount: followerCount ?? this.followerCount,
    followingCount: followingCount,
    ratingAverage: ratingAverage,
    ratingCount: ratingCount,
    isFollowing: isFollowing ?? this.isFollowing,
    followingPartnerCount: followingPartnerCount,
    coverUrl: clearCover ? null : coverUrl ?? this.coverUrl,
    partnerState: partnerState,
    professional: professional,
    isProfessional: isProfessional,
    isPartner: isPartner,
    canPost: canPost,
    phoneVerified: phoneVerified ?? this.phoneVerified,
    hasPassword: hasPassword ?? this.hasPassword,
    address: clearAddress ? null : address ?? this.address,
  );

  @override
  List<Object?> get props => [
    id,
    address,
    fullName,
    username,
    avatarUrl,
    bio,
    email,
    phone,
    followerCount,
    followingCount,
    ratingAverage,
    ratingCount,
    isFollowing,
    followingPartnerCount,
    storefront,
    joined,
    lastActive,
    online,
    phoneVerified,
    hasPassword,
    coverUrl,
    partnerState,
    professional,
    isProfessional,
    isPartner,
    canPost,
  ];
}

/// Một dòng trong danh sách người theo dõi / đang theo dõi.
class FollowUser extends Equatable {
  const FollowUser({
    required this.id,
    required this.fullName,
    required this.username,
    this.avatarUrl,
    this.isFollowing = false,
    this.isMe = false,
  });
  factory FollowUser.fromJson(Map<String, dynamic> json) => FollowUser(
    id: '${json['id']}',
    fullName: json['fullName'] as String? ?? '',
    username: json['username'] as String? ?? '',
    avatarUrl: resolveMediaUrl(json['avatarUrl'] as String?),
    isFollowing: json['isFollowing'] == true,
    isMe: json['isMe'] == true,
  );
  final String id, fullName, username;
  final String? avatarUrl;
  final bool isFollowing, isMe;

  FollowUser copyWith({bool? isFollowing}) => FollowUser(
    id: id,
    fullName: fullName,
    username: username,
    avatarUrl: avatarUrl,
    isFollowing: isFollowing ?? this.isFollowing,
    isMe: isMe,
  );

  @override
  List<Object?> get props => [
    id,
    fullName,
    username,
    avatarUrl,
    isFollowing,
    isMe,
  ];
}

enum FollowListKind { followers, following }

/// `address` của /users/me: { provinceCode, provinceName, wardCode, wardName, streetAddress }
AddressInfo? profileAddressFromJson(Object? json) {
  if (json is! Map) return null;
  final provinceCode = json['provinceCode'], wardCode = json['wardCode'];
  if (provinceCode is! String || wardCode is! String) return null;
  return AddressInfo(
    province: AdministrativeUnitModel(
      code: provinceCode,
      name: json['provinceName'] as String? ?? provinceCode,
      level: AdministrativeLevel.province,
    ),
    ward: AdministrativeUnitModel(
      code: wardCode,
      name: json['wardName'] as String? ?? wardCode,
      level: AdministrativeLevel.ward,
      parentCode: provinceCode,
    ),
    streetAddress: json['streetAddress'] as String? ?? '',
  );
}

/// Body `address` của PATCH /users/me (null để xoá)
Map<String, dynamic>? profileAddressPayload(AddressInfo? address) =>
    address == null
    ? null
    : {
        'provinceCode': address.province.code,
        'wardCode': address.ward.code,
        'streetAddress': address.streetAddress.trim(),
      };
