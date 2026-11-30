import 'package:flutter_test/flutter_test.dart';
import 'package:restore/modules/my_shop/models/shop_terms.dart';

String _text(String locale, int fee) => shopTerms(
  locale,
  fee,
).expand((section) => [section.title, ...section.body]).join('\n');

void main() {
  test('terms version covers the free Professional application policy', () {
    expect(shopTermsVersion, '2026-12-professional');
    final vi = _text('vi', 199);
    expect(vi, contains('Gửi hồ sơ miễn phí.'));
    expect(vi, contains('dùng thử Shop Professional 30 ngày một lần'));
    expect(vi, contains('Tên cửa hàng không bắt buộc'));
    expect(vi, contains('gói Business vẫn dùng đến thời hạn riêng'));
    expect(vi, isNot(contains('199')));
    expect(vi, _text('vi', 0));
  });

  test(
    'both locales require active Professional access for Feeds and Spotlight',
    () {
      final vi = _text('vi', 0);
      final en = _text('en', 199);
      expect(vi, contains('Chỉ được đăng bài Feeds và mua Spotlight'));
      expect(vi, contains('trong thời gian dùng thử hoặc còn hạn trả phí'));
      expect(en, contains('Submitting an application is free.'));
      expect(en, contains('one 30-day Shop Professional trial'));
      expect(
        en,
        contains('Posting on Feeds and buying Spotlight require an active'),
      );
      expect(
        en,
        contains('its Business plan continues until its own expiry date'),
      );
      expect(en, _text('en', 0));
      expect(en, isNot(contains('199')));
    },
  );
}
