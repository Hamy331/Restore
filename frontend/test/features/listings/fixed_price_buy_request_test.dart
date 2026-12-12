import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/chat/models/chat_models.dart';
import 'package:restore/features/listings/models/product_detail.dart';
import 'package:restore/features/listings/views/product_detail/widgets/product_detail_bottom_bar.dart';
import 'package:restore/features/listings/views/product_detail/widgets/product_detail_offer_sheet.dart';

ProductDetail _detail({required bool negotiable}) => ProductDetail(
  listing: ListingModel(
    id: 'rice',
    ownerId: 'seller',
    title: 'Gạo ST25',
    description: '',
    price: 25000,
    isNegotiable: negotiable,
  ),
  seller: const UserModel(
    id: 'seller',
    email: '',
    fullName: 'Hà My',
    username: 'hamy',
  ),
  areaLabel: '',
);

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

ProductDetailBottomBar _bar(ProductDetail detail, VoidCallback onOffer) =>
    ProductDetailBottomBar(
      detail: detail,
      isSubmitting: false,
      onChat: () {},
      onSave: () {},
      onOffer: onOffer,
      onEdit: () {},
      onBoost: () {},
      onFeature: () {},
    );

void main() {
  test('fixed-price listings send buy requests, not offers', () {
    final fixed = _detail(negotiable: false);
    expect(fixed.canMakeOffer, isTrue);
    expect(fixed.canNegotiate, isFalse);
    expect(_detail(negotiable: true).canNegotiate, isTrue);
  });

  testWidgets('bottom bar shows Mua for fixed price, Trả giá otherwise', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_bar(_detail(negotiable: false), () {})));
    expect(find.text('Mua'), findsOneWidget);
    expect(find.text('Trả giá'), findsNothing);

    await tester.pumpWidget(_app(_bar(_detail(negotiable: true), () {})));
    expect(find.text('Trả giá'), findsOneWidget);
    expect(find.text('Mua'), findsNothing);
  });

  testWidgets('Mua opens a buy request confirmation at the listed price', (
    tester,
  ) async {
    final detail = _detail(negotiable: false);
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) =>
              _bar(detail, () => showProductOfferSheet(context, detail)),
        ),
      ),
    );
    await tester.tap(find.text('Mua'));
    await tester.pumpAndSettle();

    expect(find.text('Gửi yêu cầu mua?'), findsOneWidget);
    expect(find.textContaining('25.000'), findsOneWidget);
    expect(find.text('Gửi yêu cầu'), findsOneWidget);
    // Không có ô nhập giá như form trả giá
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Gửi yêu cầu mua?'), findsNothing);
  });

  test('buy request flags come from server data', () {
    final message = ChatMessage.fromJson({
      'id': 'm1',
      'senderId': 'buyer',
      'text': 'Tôi muốn mua · 25.000 đ',
      'createdAt': '2026-12-05T00:00:00Z',
      'listingPreview': {
        'id': 'rice',
        'title': 'Gạo ST25',
        'price': '25000',
        'offerPrice': 25000,
        'offerId': 'offer1',
        'buyRequest': true,
      },
    });
    expect(message.buyRequest, isTrue);
    expect(message.offerAmount, 25000);

    final trade = ChatTrade.fromJson({
      'title': 'Gạo ST25',
      'stage': 'open',
      'canOffer': true,
      'fixedPrice': true,
    });
    expect(trade.fixedPrice, isTrue);
  });
}
