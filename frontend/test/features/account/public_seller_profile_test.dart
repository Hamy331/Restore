import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/account/views/public_profile/public_profile_view.dart';
import 'package:restore/features/account/views/reviews/seller_reviews_view.dart';
import 'package:restore/features/account/widgets/profile_header.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';

void main() {
  for (final tier in ['PERSONAL', 'BASIC', 'PRO']) {
    testWidgets('public profile renders the $tier seller and switches tabs', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final partner = tier == 'PRO';
      const bio = 'Public seller biography';
      final requests = <RequestOptions>[];
      final fixture = InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final Object data = switch (options.path) {
            '/users/seller' => {
              'id': 'seller',
              'fullName': 'Lan',
              'username': 'lan',
              'bio': bio,
              'avatarUrl': '/api/v1/media/avatars/lan_new.png',
              'phoneVerified': partner,
              'isPartner': partner,
              'isProfessional': partner,
              'createdAt': '2024-01-01',
              'ratingAverage': 4.5,
              'ratingCount': 2,
              'storefront': {
                'tier': tier,
                'listingCount': 1,
                'isProfessional': partner,
                'isPartner': partner,
              },
            },
            '/users/seller/reviews' => {
              'items': [],
              'hasMore': false,
              'tags': [],
              'count': 2,
              'sellers': 1,
              'average': 4.5,
            },
            '/feeds' => {
              'items': [
                if (partner)
                  {
                    'id': 'post',
                    'author': {'id': 'seller', 'fullName': 'Lan Store'},
                    'text': 'New stock',
                    'createdAt': '2025-06-01',
                  },
              ],
            },
            '/listings' => [
              {
                'id': 'product',
                'ownerId': 'seller',
                'title': 'Laptop Dell',
                'price': '1000000',
              },
            ],
            _ => <String, dynamic>{},
          };
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'data': data},
            ),
          );
        },
      );
      ApiClient().dio.interceptors.insert(0, fixture);
      addTearDown(() => ApiClient().dio.interceptors.remove(fixture));
      Widget profileApp(Widget home) => BlocProvider(
        create: (_) => AuthBloc(ApiAuthRepository()),
        child: MaterialApp(
          locale: Locale(partner ? 'vi' : 'en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: home,
        ),
      );
      await tester.pumpWidget(
        profileApp(const PublicProfileView(userId: 'seller')),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(TabBar)))!;
      // Bố cục kiểu Carousell: cửa hàng có nhãn Đối tác + dấu xác minh, ảnh bìa
      // một màu khi chưa có ảnh; gói tài khoản (BASIC) không đổi nhãn
      expect(find.widgetWithText(Tab, l.accListings), findsOneWidget);
      expect(find.text(bio), findsNothing);
      expect(
        find.byKey(const ValueKey('partner-badge')),
        partner ? findsOneWidget : findsNothing,
      );
      // Đối tác mang dấu cửa hàng cạnh tên thay cho dấu tích xanh
      expect(
        find.byKey(const ValueKey('professional-badge')),
        partner ? findsOneWidget : findsNothing,
      );
      expect(find.byKey(const ValueKey('profile-verified')), findsNothing);
      expect(find.byKey(const ValueKey('profile-cover-plain')), findsOneWidget);
      expect(find.text('@lan'), findsOneWidget);
      expect(find.byKey(const ValueKey('profile-tenure')), findsOneWidget);
      // Tên shop nằm trong Text.rich cùng dấu xác minh
      expect(find.textContaining('Lan', findRichText: true), findsWidgets);
      expect(
        tester.widget<ProfileAvatar>(find.byType(ProfileAvatar)).url,
        endsWith('/avatars/lan_new.png'),
      );
      expect(
        requests
            .singleWhere((r) => r.path == '/listings')
            .queryParameters['ownerId'],
        'seller',
      );
      expect(
        requests
            .singleWhere((r) => r.path == '/feeds')
            .queryParameters['authorId'],
        'seller',
      );
      await tester.tap(find.text(l.feedFollow));
      await tester.pumpAndSettle();
      expect(requests.last.path, '/users/seller/follow');
      expect(find.text(l.feedUnfollow), findsOneWidget);
      // đầu trang cuộn đi, tab vẫn ghim
      await tester.drag(find.byType(NestedScrollView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('Laptop Dell'), findsOneWidget);
      // Cửa hàng: tab bài đăng gọi là Bảng tin
      final postsTab = partner ? l.feedsTitle : l.accActivity;
      expect(find.widgetWithText(Tab, postsTab), findsOneWidget);
      await tester.tap(find.widgetWithText(Tab, postsTab));
      await tester.pumpAndSettle();
      expect(find.text(partner ? 'New stock' : l.feedEmpty), findsOneWidget);
      // Hồ sơ chỉ còn Tin đăng và Bài viết; đánh giá, giới thiệu, liên hệ
      // nằm ở trang đánh giá riêng
      expect(find.widgetWithText(Tab, l.reviews), findsNothing);
      expect(find.widgetWithText(Tab, l.profAbout), findsNothing);
      expect(find.byType(Tab), findsNWidgets(2));
      if (partner) {
        tester.view.physicalSize = const Size(1440, 900);
        await tester.pumpAndSettle();
        expect(find.text(bio, skipOffstage: false), findsNothing);

        await tester.pumpWidget(
          profileApp(
            const SellerReviewsView(
              userId: 'seller',
              tab: SellerReviewsTab.about,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(l.profAccountDetails), findsOneWidget);
        expect(find.byKey(const ValueKey('about-partner')), findsOneWidget);
        // Bio chỉ hiện ở tab Giới thiệu, không hiện ở đầu trang hồ sơ
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('about-bio'))).data,
          bio,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
