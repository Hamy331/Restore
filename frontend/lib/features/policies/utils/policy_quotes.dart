import 'package:restore/core/utils/helpers/vietnamese_text.dart';

/// [text] có phải là chỗ trợ lý AI đã dẫn không. Bài trong app và tài liệu của
/// trợ lý viết hơi khác nhau (bảng thành gạch đầu dòng) nên so theo từ.
bool isQuoted(String text, List<String> quotes) {
  if (quotes.isEmpty) return false;
  final words = _words(text);
  return quotes.any((quote) {
    final quoted = _words(quote);
    final shared = words.intersection(quoted).length;
    final shorter = words.length < quoted.length ? words : quoted;
    return shared >= 3 && shared >= shorter.length * .6;
  });
}

Set<String> _words(String text) => {
  for (final match in RegExp('[a-z0-9]+').allMatches(
    // "55.000" là một số, không phải hai từ
    VietnameseText.normalize(
      text,
    ).replaceAllMapped(RegExp(r'(\d)[.,](?=\d)'), (match) => match[1]!),
  ))
    match[0]!,
};
