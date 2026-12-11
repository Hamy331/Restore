import 'package:flutter/material.dart';

/// Chỉ ghi tiếp cận khi thẻ giao với vùng cuộn đang hiển thị, không tính phần tải trước.
class FeedReachObserver extends StatefulWidget {
  const FeedReachObserver({
    super.key,
    required this.onVisible,
    required this.child,
  });
  final VoidCallback onVisible;
  final Widget child;
  @override
  State<FeedReachObserver> createState() => _FeedReachObserverState();
}

class _FeedReachObserverState extends State<FeedReachObserver>
    with WidgetsBindingObserver {
  ScrollPosition? _position;
  bool _scheduled = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_schedule);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_schedule);
    _schedule();
  }

  @override
  void didUpdateWidget(FeedReachObserver oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || (ModalRoute.of(context)?.isCurrent == false)) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.hasSize || !box.attached) return;
      Rect visible = Offset.zero & MediaQuery.sizeOf(context);
      final viewport = _position?.context.notificationContext
          ?.findRenderObject();
      if (viewport is RenderBox && viewport.hasSize) {
        visible = visible.intersect(
          viewport.localToGlobal(Offset.zero) & viewport.size,
        );
      }
      final bounds = box.localToGlobal(Offset.zero) & box.size;
      if (bounds.overlaps(visible)) widget.onVisible();
    });
  }

  @override
  void dispose() {
    _position?.removeListener(_schedule);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
