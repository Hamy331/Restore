import 'package:flutter/foundation.dart';
import 'package:restore/data/models/enums/subscription_plan.dart';

import 'app_environment.dart';

/// Gói Business đang giả lập: Miễn phí / Basic / Growing / Pro.
/// Dùng để demo giao diện mà không cần đăng ký thật;
/// đổi gói ở đây chỉ đổi giao diện trong app, backend vẫn tính theo gói
/// thật. Chỉ bật khi cần demo: đặt `"DEV_PLAN_SWITCH": true` trong file env.
/// Trạng thái người bán Professional được quản lý riêng.
class DevPlanOverride {
  DevPlanOverride._();

  /// Hiện nút TEST đổi gói ở trang chủ
  static bool get enabled =>
      AppEnvironment.devPlanSwitch || AppEnvironment.useMockData;

  static final ValueNotifier<SubscriptionPlan> plan = ValueNotifier(
    SubscriptionPlan.personal,
  );

  /// Chuyển sang gói kế tiếp, hết vòng thì quay lại Miễn phí.
  static void next() {
    const plans = SubscriptionPlan.values;
    plan.value = plans[(plan.value.index + 1) % plans.length];
  }
}
