import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/shared/widgets/desktop/desktop_layout.dart';

import '../models/policy_content.dart';
import 'widgets/policy_article.dart';
import 'widgets/policy_hub.dart';

/// Chính sách RoundStore: `/policies` là trang danh mục,
/// `/policies?section=reviews` mở thẳng một bài, thêm `&at=quy-tac` thì cuộn tới
/// mục đó.
class PoliciesView extends StatelessWidget {
  const PoliciesView({
    super.key,
    this.section,
    this.at,
    this.quotes = const [],
  });

  static const path = '/policies';
  static String sectionPath(String id, {String? at}) =>
      '$path?section=$id${at == null ? '' : '&at=$at'}';

  final String? section;

  /// [PolicySection.slug] của mục cần cuộn tới
  final String? at;

  /// Những dòng trợ lý AI vừa dẫn, tô sáng trong mục [at]
  final List<String> quotes;

  @override
  Widget build(BuildContext context) {
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final desktop = isDesktopLayout(context);
    final policy = findPolicy(section);

    // Web: mỗi bài là một trang trong lịch sử trình duyệt. Điện thoại: đọc từ
    // bài này sang bài khác thì thay trang, nút quay lại về nơi đã mở.
    void open(String location) => desktop || policy == null
        ? context.push(location)
        : context.pushReplacement(location);

    final Widget content;
    if (policy == null) {
      content = PolicyHub(
        vi: vi,
        desktop: desktop,
        onOpen: (policy) => open(sectionPath(policy.id)),
      );
    } else {
      // Đổi bài thì tạo vùng cuộn mới, luôn bắt đầu từ đầu bài
      final key = ValueKey((policy.id, at));
      final article = PolicyArticle(
        key: key,
        policy: policy,
        at: at,
        quotes: quotes,
        vi: vi,
        desktop: desktop,
        onOpen: (policy) => open(sectionPath(policy.id)),
        onOpenHub: () => open(path),
      );
      content = desktop
          ? DesktopPage(
              key: key,
              padding: const EdgeInsets.only(top: 24, bottom: 96),
              slivers: [SliverToBoxAdapter(child: article)],
            )
          : SingleChildScrollView(
              key: key,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: article,
            );
    }
    if (desktop) return Material(color: AppColors.surface, child: content);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.footerPolicies),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(AppIcons.back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(policy == null ? '/home' : path),
        ),
      ),
      body: SafeArea(top: false, child: content),
    );
  }
}
