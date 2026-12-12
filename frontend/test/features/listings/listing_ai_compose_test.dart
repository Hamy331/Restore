import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/data/models/category_model.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/features/ai/services/ai_features.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_bloc.dart';
import 'package:restore/features/listings/data/listing_mock_data.dart';
import 'package:restore/features/listings/bloc/create_listing/create_listing_event.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:restore/features/listings/repositories/listing_ai_repository.dart';
import 'package:restore/features/listings/repositories/listings_repository.dart';
import 'package:restore/features/listings/repositories/posting_quota_repository.dart';
import 'package:restore/features/listings/views/item_details/item_details_view.dart';
import 'package:restore/features/listings/views/item_details/widgets/ai_suggestion_sheet.dart';
import 'package:restore/features/listings/views/item_details/widgets/listing_attribute_field.dart';

/// Ảnh JPEG giả (chỉ cần byte đầu đúng)
final _jpeg = Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);

/// Adapter Dio giả: ghi lại request, trả [body] dạng JSON
class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.body);

  final Object body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// AI giả: trả [suggestion], ghi lại lời kể và lượt đánh dấu đã dùng
class _FakeAi extends ListingAiRepository {
  _FakeAi(this.suggestion) : super(dio: Dio());

  final ListingAiSuggestion suggestion;
  final notes = <String>[];
  final applied = <String>[];

  @override
  Future<ListingAiSuggestion> compose({
    required List<String> images,
    required String categoryId,
    String subcategoryId = '',
    String note = '',
  }) async {
    notes.add(note);
    return suggestion;
  }

  @override
  Future<void> markApplied(String composeId) async => applied.add(composeId);
}

/// AI bị admin tắt giữa chừng
class _DisabledAi extends _FakeAi {
  _DisabledAi() : super(_suggestion);

  @override
  Future<ListingAiSuggestion> compose({
    required List<String> images,
    required String categoryId,
    String subcategoryId = '',
    String note = '',
  }) async => throw const ListingAiException(code: 'AI_DISABLED');
}

Future<CreateListingBloc> _vehicleBloc() async {
  final bloc = CreateListingBloc(
    listingsRepository: MockListingsRepository(),
    categoryRepository: MockCategoryRepository(latency: Duration.zero),
    postingQuotaRepository: MockPostingQuotaRepository(),
  );
  bloc.add(const CategoriesRequested());
  await bloc.stream.firstWhere((state) => state.categories.isNotEmpty);
  bloc.add(const CategorySelected('vehicles', ''));
  await bloc.stream.firstWhere((s) => s.draft.categoryId == 'vehicles');
  return bloc;
}

const _suggestion = ListingAiSuggestion(
  composeId: 'c1',
  title: 'Honda Vision màu đỏ',
  description: 'Xe Honda Vision màu đỏ, yên còn đẹp.',
  attributes: {
    'vehicle_type': AiAttributeValue('motorbike', AiAttributeSource.photo),
    'brand': AiAttributeValue('Honda', AiAttributeSource.note),
    // Trường số / có-không: app không bao giờ điền dù máy chủ có trả
    'year': AiAttributeValue('2021', AiAttributeSource.note),
    'has_papers': AiAttributeValue('true', AiAttributeSource.note),
  },
);

void main() {
  test(
    'repository sends the first 3 photos as base64 with note and category',
    () async {
      final adapter = _JsonAdapter({
        'success': true,
        'data': {
          'composeId': 'c1',
          'categoryMatch': true,
          'title': 'Honda Vision',
          'description': 'Xe đẹp.',
          'attributes': {
            'brand': {'value': 'Honda', 'from': 'note'},
            'broken': 'x',
          },
          'prohibited': false,
          'reason': '',
          'noteIgnored': true,
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter;
      final repository = ListingAiRepository(
        dio: dio,
        readImage: (_) async => _jpeg,
      );

      final result = await repository.compose(
        images: ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'],
        categoryId: 'vehicles',
        subcategoryId: 'motorbike',
        note: '  xe chính chủ  ',
      );

      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(adapter.requests.single.path, '/listings/ai/compose');
      expect((body['images'] as List).length, 3);
      expect((body['images'] as List).first, {
        'mimeType': 'image/jpeg',
        'data': base64Encode(_jpeg),
      });
      expect(body['categoryId'], 'vehicles');
      expect(body['subcategoryId'], 'motorbike');
      expect(body['note'], 'xe chính chủ');
      expect(result.composeId, 'c1');
      expect(result.attributes.keys, ['brand']);
      expect(result.attributes['brand']!.from, AiAttributeSource.note);
      expect(result.noteIgnored, isTrue);
      expect(result.hasContent, isTrue);
    },
  );

  test(
    'repository leaves out an empty note and a missing subcategory',
    () async {
      final adapter = _JsonAdapter({
        'data': {'composeId': 'c2', 'categoryMatch': false},
      });
      final repository = ListingAiRepository(
        dio: Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = adapter,
        readImage: (_) async => _jpeg,
      );
      final result = await repository.compose(
        images: ['a.jpg'],
        categoryId: 'fashion',
        note: '   ',
      );
      final body = adapter.requests.single.data as Map<String, dynamic>;
      expect(body.containsKey('note'), isFalse);
      expect(body.containsKey('subcategoryId'), isFalse);
      expect(result.categoryMatch, isFalse);
      expect(result.hasContent, isFalse);
    },
  );

  test(
    'only select / text fields of the category that are still empty are applied',
    () async {
      final bloc = await _vehicleBloc();
      addTearDown(bloc.close);
      bloc.add(const AttributeChanged('brand', 'Yamaha'));
      await bloc.stream.firstWhere(
        (s) => s.draft.attributes['brand'] == 'Yamaha',
      );
      final state = bloc.state;
      final result = applicableAiAttributes(
        const ListingAiSuggestion(
          composeId: 'x',
          attributes: {
            'vehicle_type': AiAttributeValue(
              'motorbike',
              AiAttributeSource.photo,
            ),
            'brand': AiAttributeValue('Honda', AiAttributeSource.photo),
            'model': AiAttributeValue('Vision', AiAttributeSource.photo),
            'year': AiAttributeValue('2021', AiAttributeSource.note),
            'has_papers': AiAttributeValue('true', AiAttributeSource.note),
            'unknown': AiAttributeValue('x', AiAttributeSource.photo),
          },
        ),
        state.category,
        state.draft,
      );
      expect(result, {'vehicle_type': 'motorbike', 'model': 'Vision'});
      expect(
        applicableAiAttributes(
          const ListingAiSuggestion(
            composeId: 'x',
            attributes: {
              'vehicle_type': AiAttributeValue('boat', AiAttributeSource.photo),
            },
          ),
          state.category,
          state.draft,
        ),
        isEmpty,
      );
    },
  );

  test('applying keeps what the seller typed and shows errors', () async {
    final bloc = await _vehicleBloc();
    addTearDown(bloc.close);
    bloc.add(const AttributeChanged('brand', 'Yamaha'));
    bloc.add(
      const AiSuggestionApplied(
        title: 'Honda Vision',
        description: 'Xe đẹp.',
        attributes: {'brand': 'Honda', 'vehicle_type': 'motorbike'},
      ),
    );
    final applied = await bloc.stream.firstWhere((s) => s.draft.aiAssisted);
    expect(applied.draft.title, 'Honda Vision');
    expect(applied.draft.description, 'Xe đẹp.');
    expect(applied.draft.attributes['brand'], 'Yamaha');
    expect(applied.draft.attributes['vehicle_type'], 'motorbike');
    expect(applied.showErrors, isTrue);
    expect(
      applied.draft.toPayload(category: applied.category)['aiAssisted'],
      isTrue,
    );

    // Người bán tự sửa sau đó thì vẫn tính là có dùng AI soạn
    bloc.add(const TitleChanged('Honda Vision 2021'));
    final edited = await bloc.stream.firstWhere(
      (s) => s.draft.title == 'Honda Vision 2021',
    );
    expect(edited.draft.aiAssisted, isTrue);
  });

  testWidgets('a text field picks up a value the AI filled', (tester) async {
    final attribute = ListingMockData.categories
        .map(CategoryModel.fromJson)
        .firstWhere((c) => c.id == 'vehicles')
        .attributes
        .firstWhere((a) => a.key == 'model');
    Widget field(String? value) => MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: ListingAttributeField(
          key: const ValueKey('model'),
          attribute: attribute,
          value: value,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pumpWidget(field(null));
    expect(find.text('Vision'), findsNothing);
    await tester.pumpWidget(field('Vision'));
    expect(find.text('Vision'), findsOneWidget);
  });

  group('compose flow on the details step', () {
    Future<CreateListingBloc> pumpDetails(
      WidgetTester tester,
      ListingAiRepository ai,
    ) async {
      // Tạo bloc trong zone của test để BlocBuilder nhận state theo từng pump
      final bloc = CreateListingBloc(
        listingsRepository: MockListingsRepository(),
        categoryRepository: MockCategoryRepository(latency: Duration.zero),
        postingQuotaRepository: MockPostingQuotaRepository(),
      );
      addTearDown(bloc.close);
      bloc
        ..add(const CategoriesRequested())
        ..add(const CategorySelected('vehicles', ''))
        ..add(const PhotosAdded(['https://api.test/photo.jpg']));
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => ItemDetailsView(ai: ai),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.binding.setSurfaceSize(const Size(500, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('vi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return bloc;
    }

    Future<void> openAndCompose(WidgetTester tester, String note) async {
      await tester.tap(find.text('Soạn bằng AI'));
      await tester.pumpAndSettle();
      expect(find.text('Kể nhanh về món đồ'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('ai-brief-note')), note);
      await tester.tap(find.text('Soạn ngay'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'suggestion shows sources and manual fields, then fills the form',
      (tester) async {
        final ai = _FakeAi(_suggestion);
        final bloc = await pumpDetails(tester, ai);
        await openAndCompose(tester, 'Honda chính chủ');

        expect(ai.notes, ['Honda chính chủ']);
        expect(find.text('Gợi ý từ AI'), findsOneWidget);
        expect(find.textContaining('(từ ảnh)'), findsOneWidget);
        expect(find.textContaining('(lời bạn)'), findsOneWidget);
        expect(find.textContaining('Bạn tự điền:'), findsOneWidget);
        expect(find.textContaining('Năm sản xuất'), findsWidgets);

        await tester.tap(find.text('Dùng nội dung này'));
        await tester.pumpAndSettle();

        final draft = bloc.state.draft;
        expect(draft.title, 'Honda Vision màu đỏ');
        expect(draft.attributes['brand'], 'Honda');
        expect(draft.attributes['vehicle_type'], 'motorbike');
        expect(draft.attributes.containsKey('year'), isFalse);
        expect(draft.attributes.containsKey('has_papers'), isFalse);
        expect(draft.aiAssisted, isTrue);
        expect(bloc.state.showErrors, isTrue);
        expect(ai.applied, ['c1']);
      },
    );

    testWidgets('category mismatch only warns and fills nothing', (
      tester,
    ) async {
      final ai = _FakeAi(
        const ListingAiSuggestion(composeId: 'c2', categoryMatch: false),
      );
      final bloc = await pumpDetails(tester, ai);
      await openAndCompose(tester, '');
      expect(find.textContaining('không phù hợp với ảnh'), findsOneWidget);
      expect(find.text('Gợi ý từ AI'), findsNothing);
      expect(bloc.state.draft.aiAssisted, isFalse);
      expect(ai.applied, isEmpty);
      // Toast tự đóng sau 3 giây
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a suspected prohibited item can only be closed', (
      tester,
    ) async {
      final ai = _FakeAi(
        const ListingAiSuggestion(
          composeId: 'c3',
          prohibited: true,
          reason: 'Ảnh có thuốc lá.',
        ),
      );
      final bloc = await pumpDetails(tester, ai);
      await openAndCompose(tester, '');
      expect(find.textContaining('Ảnh có thuốc lá.'), findsOneWidget);
      expect(find.text('Dùng nội dung này'), findsNothing);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(bloc.state.draft.aiAssisted, isFalse);
      expect(ai.applied, isEmpty);
    });

    testWidgets('the compose button is hidden while the admin has it off', (
      tester,
    ) async {
      addTearDown(() => AiFeatures.flags.value = const AiFeatureFlags());
      AiFeatures.flags.value = const AiFeatureFlags(compose: false);
      await pumpDetails(tester, _FakeAi(_suggestion));
      expect(find.text('Soạn bằng AI'), findsNothing);
      AiFeatures.flags.value = const AiFeatureFlags();
      await tester.pump();
      expect(find.text('Soạn bằng AI'), findsOneWidget);
    });

    testWidgets('AI_DISABLED while composing warns and hides the button', (
      tester,
    ) async {
      addTearDown(() => AiFeatures.flags.value = const AiFeatureFlags());
      await pumpDetails(tester, _DisabledAi());
      await openAndCompose(tester, '');
      expect(find.text('Tính năng AI soạn tin đang tạm tắt.'), findsOneWidget);
      expect(AiFeatures.flags.value.compose, isFalse);
      expect(find.text('Soạn bằng AI'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('closing the brief sheet does not call the AI', (tester) async {
      final ai = _FakeAi(_suggestion);
      await pumpDetails(tester, ai);
      await tester.tap(find.text('Soạn bằng AI'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(ai.notes, isEmpty);
    });
  });
}
