import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';

/// Trang desktop cuộn bằng một thanh cuộn chung như trang web: phần nội dung
/// ([DesktopGrowingPage]) cao theo nội dung của trang, chân trang nằm ngay
/// dưới. Đầu trang nằm ngoài, luôn ở trên cùng.
///
/// [grow] = false: phần nội dung cao đúng một màn hình và tự cuộn bên trong
/// (trợ lý AI, bản đồ Gần bạn cần ô nhập / bản đồ luôn nằm trong màn hình).
class DesktopPageScroll extends StatefulWidget {
  const DesktopPageScroll({
    super.key,
    required this.child,
    required this.footer,
    this.grow = true,
  });

  final Widget child;
  final Widget footer;
  final bool grow;

  @override
  State<DesktopPageScroll> createState() => _DesktopPageScrollState();
}

class _DesktopPageScrollState extends State<DesktopPageScroll> {
  final _controller = ScrollController();
  final _viewportKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _DesktopPageScope(
      height: box.maxHeight,
      grow: widget.grow,
      controller: _controller,
      viewportKey: _viewportKey,
      // Thanh cuộn dọc luôn hiện ở mép phải như của trình duyệt, kéo được
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        trackVisibility: true,
        interactive: true,
        thickness: 10,
        radius: const Radius.circular(5),
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            key: _viewportKey,
            controller: _controller,
            child: Column(children: [widget.child, widget.footer]),
          ),
        ),
      ),
    ),
  );
}

class _DesktopPageScope extends InheritedWidget {
  const _DesktopPageScope({
    required this.height,
    required this.grow,
    required this.controller,
    required this.viewportKey,
    required super.child,
  });

  /// Chiều cao vùng nhìn thấy dưới đầu trang
  final double height;
  final bool grow;
  final ScrollController controller;
  final GlobalKey viewportKey;

  static _DesktopPageScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_DesktopPageScope>();

  @override
  bool updateShouldNotify(_DesktopPageScope old) =>
      height != old.height || grow != old.grow || controller != old.controller;
}

/// Khung chứa trang con trong [DesktopPageScroll]: cao bằng nội dung của
/// danh sách cuộn chính trong trang (ít nhất hết màn hình trừ [chrome]), nên
/// danh sách không còn cuộn riêng mà cả trang cuộn.
///
/// Trang tải thêm khi gần cuối danh sách (`extentAfter` trong
/// [ScrollNotification]) vẫn chạy: khi trang ngoài cuộn, khung báo lại cho
/// danh sách khoảng còn lại tới đáy khung.
class DesktopGrowingPage extends StatefulWidget {
  const DesktopGrowingPage({super.key, required this.child, this.chrome = 0});

  final Widget child;

  /// Phần cao quanh khung (lề trên / dưới) để trang ngắn vẫn vừa một màn hình
  final double chrome;

  @override
  State<DesktopGrowingPage> createState() => _DesktopGrowingPageState();
}

class _DesktopGrowingPageState extends State<DesktopGrowingPage> {
  double? _height;
  double? _lastViewport;
  double _lastContent = 0;
  double? _excess;
  bool _scheduled = false;
  bool _dispatching = false;
  BuildContext? _inner;
  int _innerDepth = 1 << 20;
  ScrollController? _outer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final outer = _DesktopPageScope.maybeOf(context)?.controller;
    if (outer != _outer) {
      _outer?.removeListener(_forward);
      _outer = outer?..addListener(_forward);
    }
  }

  @override
  void dispose() {
    _outer?.removeListener(_forward);
    super.dispose();
  }

  // Đo lại sau mỗi khung hình: nội dung đổi (tải xong, đổi tab) thì khung
  // cao / thấp theo. Không tự xin khung hình mới nên không chạy khi đứng yên.
  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      _measure();
      _schedule();
    });
  }

  void _measure() {
    final scope = _DesktopPageScope.maybeOf(context);
    if (scope == null || !scope.grow) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final min = math.max(0.0, scope.height - widget.chrome);
    final viewport = _mainViewport(box);
    var target = min;
    if (viewport != null) {
      final content = _contentExtent(viewport);
      final view = viewport.size.height;
      final last = _lastViewport;
      // Phần nội dung cao theo khung nhìn (ô lấp đầy phần còn lại): khung
      // tăng bao nhiêu nội dung dài thêm bấy nhiêu, nên dừng ở chiều cao cũ
      if (last != null &&
          view > last + 0.5 &&
          (content - _lastContent - (view - last)).abs() < 0.5) {
        _excess = content - view;
      }
      _lastViewport = view;
      _lastContent = content;
      final excess = _excess;
      if (excess != null) {
        if ((content - view - excess).abs() < 0.5) return;
        _excess = null;
      }
      target = math.max(min, content + box.size.height - view);
    }
    if (_height == null || (target - _height!).abs() > 0.5) {
      setState(() => _height = target);
      _forward();
    }
  }

  /// Danh sách cuộn dọc ngoài cùng đang hiện trong trang (lớn nhất nếu có
  /// nhiều cái cùng cấp, ví dụ lúc chuyển trang)
  RenderViewportBase? _mainViewport(RenderBox root) {
    var level = <RenderObject>[root];
    while (level.isNotEmpty) {
      RenderViewportBase? best;
      final next = <RenderObject>[];
      for (final node in level) {
        if (node is RenderViewportBase && node.axis == Axis.vertical) {
          if (node.hasSize && _onScreen(node, root)) {
            if (best == null || node.size.height > best.size.height) {
              best = node;
            }
          }
          continue;
        }
        // Chỉ đi vào phần đang hiện: bỏ trang cũ nằm dưới trong Navigator,
        // con bị Offstage và các con ẩn của IndexedStack
        // (ExcludeSemantics chặn cả cây khỏi semantics nên vẫn đi vào)
        if (node is RenderExcludeSemantics) {
          node.visitChildren(next.add);
        } else {
          node.visitChildrenForSemantics(next.add);
        }
      }
      if (best != null) return best;
      level = next;
    }
    return null;
  }

  bool _onScreen(RenderBox node, RenderBox root) {
    final dx = node.localToGlobal(Offset.zero, ancestor: root).dx;
    return dx > -1 && dx < root.size.width - 1;
  }

  double _contentExtent(RenderViewportBase viewport) {
    var total = 0.0;
    viewport.visitChildren((child) {
      if (child is RenderSliver) total += child.geometry?.scrollExtent ?? 0;
    });
    return total;
  }

  bool _onNotification(ScrollNotification n) {
    if (_dispatching) return true;
    _note(n.context, n.metrics.axis, n.depth);
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    if (_dispatching) return true;
    _note(n.context, n.metrics.axis, n.depth);
    return false;
  }

  void _note(BuildContext? source, Axis axis, int depth) {
    if (source == null || axis != Axis.vertical) return;
    final current = _inner;
    if (current == null || !current.mounted || depth <= _innerDepth) {
      _inner = source;
      _innerDepth = depth;
    }
  }

  /// Báo cho danh sách trong trang khoảng còn lại tới đáy khung
  void _forward() {
    final scope = _DesktopPageScope.maybeOf(context);
    final inner = _inner;
    if (scope == null || !scope.grow || inner == null || !inner.mounted) {
      return;
    }
    final box = context.findRenderObject();
    final viewport = scope.viewportKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    if (viewport is! RenderBox || !viewport.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewTop = viewport.localToGlobal(Offset.zero).dy;
    final pixels = math.max(0.0, viewTop - top);
    final after = math.max(
      0.0,
      top + box.size.height - (viewTop + viewport.size.height),
    );
    final metrics = FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: pixels + after,
      pixels: pixels,
      viewportDimension: viewport.size.height,
      axisDirection: AxisDirection.down,
      devicePixelRatio: View.of(context).devicePixelRatio,
    );
    _dispatching = true;
    try {
      ScrollUpdateNotification(
        metrics: metrics,
        context: inner,
      ).dispatch(inner);
    } finally {
      _dispatching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = _DesktopPageScope.maybeOf(context);
    final child = NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onNotification,
        // Trang con không cuộn riêng nữa: ẩn thanh trượt của nó, chỉ dùng
        // thanh trượt dọc của cả trang
        child: scope != null && scope.grow
            ? ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(scrollbars: false),
                child: widget.child,
              )
            : widget.child,
      ),
    );
    if (scope == null) return child;
    final min = math.max(0.0, scope.height - widget.chrome);
    final height = scope.grow ? math.max(min, _height ?? min) : min;
    return SizedBox(height: height, child: child);
  }
}
