import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Vùng cuộn dọc của trang (màn có thêm vùng cuộn ngang, VD hàng tab Quản lý
/// tin, nên scrollUntilVisible phải chỉ rõ vùng cuộn)
final Finder pageScroll = find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;
