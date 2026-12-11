/// Nhóm thông báo đẩy có thể bật / tắt trong Cài đặt > Thông báo.
/// Khớp khoá của `GET/PATCH /notifications/settings` ở backend.
enum PushCategory {
  chat('chat'),
  listing('listing'),
  activity('activity'),
  wallet('wallet'),
  system('system');

  const PushCategory(this.apiValue);
  final String apiValue;
}

/// Nhóm nào đang bật push (thiếu khoá = bật). Tắt chỉ bỏ push lên máy,
/// thông báo vẫn có trong trang Thông báo.
class NotificationSettings {
  const NotificationSettings(this._enabled);

  static const allOn = NotificationSettings({});

  factory NotificationSettings.fromJson(Map<String, dynamic> json) =>
      NotificationSettings({
        for (final category in PushCategory.values)
          category: json[category.apiValue] != false,
      });

  final Map<PushCategory, bool> _enabled;

  bool isOn(PushCategory category) => _enabled[category] ?? true;

  NotificationSettings copyWith(PushCategory category, bool on) =>
      NotificationSettings({..._enabled, category: on});
}
