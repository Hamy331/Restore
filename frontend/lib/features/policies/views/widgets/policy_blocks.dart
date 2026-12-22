import 'package:flutter/material.dart';
import 'package:restore/core/constants/app_colors.dart';
import 'package:restore/core/constants/app_icons.dart';

import '../../models/policy_models.dart';
import '../../utils/policy_quotes.dart';

/// Cỡ chữ thân bài, dùng cho cả điện thoại và web
const policyBody = TextStyle(
  fontSize: 17,
  height: 1.6,
  letterSpacing: 0,
  color: AppColors.textPrimary,
);

/// Một khối nội dung chính sách (đoạn, gạch đầu dòng, bảng, các bước, ghi chú)
class PolicyBlockView extends StatelessWidget {
  const PolicyBlockView({
    super.key,
    required this.block,
    required this.vi,
    required this.compact,
    this.quotes = const [],
  });
  final PolicyBlock block;
  final bool vi;

  /// Màn hình hẹp: bảng dùng chữ và lề ô nhỏ hơn
  final bool compact;

  /// Những dòng trợ lý AI vừa dẫn: đoạn, gạch đầu dòng hoặc dòng bảng trùng
  /// nội dung được tô nền
  final List<String> quotes;

  Widget _mark(String text, Widget child) => isQuoted(text, quotes)
      ? Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: AppColors.actionSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        )
      : child;

  @override
  Widget build(BuildContext context) => switch (block) {
    PolicyParagraph(:final text) => _mark(
      text.of(vi),
      Text(text.of(vi), style: policyBody),
    ),
    PolicySubheading(:final text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text.of(vi),
        style: policyBody.copyWith(
          fontSize: 19,
          height: 1.4,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    PolicyBullets(:final items) => Column(
      spacing: 12,
      children: [
        for (final item in items)
          _mark(
            item.of(vi),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(6, 11, 14, 0),
                  child: CircleAvatar(
                    radius: 3,
                    backgroundColor: AppColors.textPrimary,
                  ),
                ),
                Expanded(child: Text(item.of(vi), style: policyBody)),
              ],
            ),
          ),
      ],
    ),
    final PolicyTable table => _TableView(
      table: table,
      vi: vi,
      compact: compact,
      quotes: quotes,
    ),
    PolicySteps(:final steps) => Column(
      spacing: 22,
      children: [
        for (final (index, (title, body)) in steps.indexed)
          _mark(
            '${title.of(vi)} ${body.of(vi)}',
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.actionSoft,
                  child: Text(
                    '${index + 1}',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.actionPrimaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        title.of(vi),
                        style: policyBody.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(body.of(vi), style: policyBody),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    PolicyNote(:final text, :final warning) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: warning ? AppColors.warningBg : AppColors.actionSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(
              warning ? AppIcons.warning : AppIcons.info,
              size: 22,
              color: warning ? AppColors.warning : AppColors.actionPrimaryDark,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(text.of(vi), style: policyBody)),
        ],
      ),
    ),
  };
}

class _TableView extends StatelessWidget {
  const _TableView({
    required this.table,
    required this.vi,
    required this.compact,
    required this.quotes,
  });
  final PolicyTable table;
  final bool vi;
  final bool compact;
  final List<String> quotes;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: AppColors.border);
    final many = table.header.length > 2;
    Widget cell(int column, PolicyText text, FontWeight weight) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: !compact
            ? 18
            : many
            ? 7
            : 12,
        vertical: compact ? 12 : 14,
      ),
      child: Text(
        text.of(vi),
        textAlign: table.numeric && column > 0
            ? TextAlign.right
            : TextAlign.left,
        style: policyBody.copyWith(
          fontSize: !compact
              ? 16
              : many
              ? 14
              : 15,
          height: 1.5,
          fontWeight: weight,
          fontFeatures: table.numeric
              ? const [FontFeature.tabularFigures()]
              : null,
        ),
      ),
    );

    // Viền vẽ đè lên bảng để nền dòng tiêu đề không che góc bo
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: const Border.fromBorderSide(line),
      ),
      child: Table(
        columnWidths: {
          for (final (index, flex) in table.flex.indexed)
            index: _WordSafeColumnWidth(flex.toDouble()),
        },
        border: const TableBorder(horizontalInside: line),
        children: [
          TableRow(
            decoration: const BoxDecoration(color: AppColors.fill),
            children: [
              for (final (index, text) in table.header.indexed)
                TableCell(
                  verticalAlignment: TableCellVerticalAlignment.bottom,
                  child: cell(index, text, FontWeight.w600),
                ),
            ],
          ),
          for (final row in table.rows)
            TableRow(
              decoration:
                  isQuoted(row.map((text) => text.of(vi)).join(' '), quotes)
                  ? const BoxDecoration(color: AppColors.actionSoft)
                  : null,
              children: [
                for (final (index, text) in row.indexed)
                  cell(
                    index,
                    text,
                    index == 0 ? FontWeight.w500 : FontWeight.w400,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Chia cột theo tỉ lệ nhưng không hẹp hơn từ dài nhất trong cột, để giá tiền
/// không bị ngắt giữa chừng trên điện thoại nhỏ.
class _WordSafeColumnWidth extends TableColumnWidth {
  const _WordSafeColumnWidth(this.value);
  final double value;

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      cells.fold(0, (width, cell) {
        final word = cell.getMinIntrinsicWidth(double.infinity);
        return word > width ? word : width;
      });

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) =>
      minIntrinsicWidth(cells, containerWidth);

  @override
  double flex(Iterable<RenderBox> cells) => value;
}
