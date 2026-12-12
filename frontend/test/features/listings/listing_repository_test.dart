import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:restore/core/network/api_client.dart';
import 'package:restore/features/listings/repositories/category_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restore/data/models/listing_model.dart';
import 'package:restore/data/models/enums/listing_status.dart';
import 'package:restore/features/listings/models/listing_draft.dart';
import 'package:restore/features/listings/repositories/listings_repository.dart';
import 'package:restore/shared/models/paged_result.dart';

void main() {
  test('condition options use the namespaced catalog endpoint', () async {
    final client = ApiClient();
    String? requestedPath;
    final fixture = InterceptorsWrapper(
      onRequest: (request, handler) {
        requestedPath = request.path;
        handler.resolve(
          Response(
            requestOptions: request,
            data: <String, dynamic>{
              'data': [
                {'condition': 'NEW', 'name': 'Mới'},
              ],
            },
            statusCode: 200,
          ),
        );
      },
    );
    client.dio.interceptors.insert(0, fixture);
    addTearDown(() => client.dio.interceptors.remove(fixture));
    final options = await ApiCategoryRepository(
      apiClient: client,
    ).getActiveConditions();
    expect(requestedPath, '/catalog/conditions');
    expect(options.values.single, 'Mới');
  });
  test('owner draft resumes unset condition/price and server media origin', () {
    final item = ListingModel.fromJson({
      'id': 'draft',
      'status': 'DRAFT',
      'price': '0',
      'condition': null,
      'images': ['/api/v1/listings/media/test.png'],
      'attributes': {'year': 2026},
    }, apiBaseUrl: 'http://localhost:3000/api/v1');
    final draft = ListingDraft.fromListing(item);
    expect(draft.price, isNull);
    expect(draft.condition, isNull);
    expect(draft.attributes['year'], '2026');
    expect(
      draft.images.single,
      'http://localhost:3000/api/v1/listings/media/test.png',
    );
    expect(draft.toPayload(category: null).containsKey('images'), false);
    expect(
      PagedResult.fromJson(
        {
          'data': [],
          'pagination': {'totalPages': 2},
        },
        ListingModel.fromJson,
        page: 1,
        pageSize: 20,
      ).hasMore,
      true,
    );
  });
  test(
    'partial upload keeps ID and uploaded URL for retry without duplicate upload',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
      var uploads = 0;
      var creates = 0;
      var shouldFail = true;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            Object body = {'success': true};
            if (request.path == '/listings/drafts' ||
                request.path == '/listings/drafts/saved') {
              if (request.method == 'POST') creates++;
              body = {
                'data': {'id': 'saved', 'status': 'DRAFT', 'images': []},
              };
            } else if (request.method == 'POST' &&
                request.path.endsWith('/images')) {
              uploads++;
              if (uploads == 2 && shouldFail) {
                handler.reject(
                  DioException(
                    requestOptions: request,
                    type: DioExceptionType.connectionError,
                  ),
                );
                return;
              }
              body = {
                'data': {'url': '/api/v1/listings/media/$uploads.png'},
              };
            } else if (request.path.endsWith('/publish')) {
              body = {
                'data': {
                  'id': 'saved',
                  'status': 'PENDING',
                  'images': [
                    '/api/v1/listings/media/1.png',
                    '/api/v1/listings/media/3.png',
                  ],
                },
              };
            } else if (request.path.contains('/mine/')) {
              body = {
                'data': {'id': 'saved', 'status': 'DRAFT', 'images': []},
              };
            }
            handler.resolve(
              Response(requestOptions: request, data: body, statusCode: 200),
            );
          },
        ),
      );
      final repository = ApiListingsRepository(
        dio: dio,
        readImage: (_) =>
            Future.value(Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10])),
      );
      ListingDraft? partial;
      try {
        await repository.saveDraft(
          const ListingDraft(
            images: ['blob:http://localhost/a', 'blob:http://localhost/b'],
          ),
          null,
        );
        fail('Expected second upload to fail');
      } on ListingSaveException catch (error) {
        partial = error.draft;
      }
      expect(partial.id, 'saved');
      expect(
        partial.images.first,
        'http://localhost:3000/api/v1/listings/media/1.png',
      );
      expect(partial.images.last, 'blob:http://localhost/b');
      shouldFail = false;
      final published = await repository.publish(partial, null);
      expect(creates, 1);
      expect(uploads, 3);
      expect(published.status, ListingStatus.pending);
    },
  );

  test(
    'publish creates the listing directly, retry updates it instead of creating again',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
      final calls = <String>[];
      var uploads = 0;
      var failUpload = true;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            calls.add('${request.method} ${request.path}');
            Object body = {'success': true};
            if (request.path == '/listings' ||
                request.path == '/listings/new') {
              body = {
                'data': {'id': 'new', 'status': 'PENDING', 'images': []},
              };
            } else if (request.method == 'POST' &&
                request.path.endsWith('/images')) {
              uploads++;
              if (uploads == 2 && failUpload) {
                handler.reject(
                  DioException(
                    requestOptions: request,
                    type: DioExceptionType.connectionError,
                  ),
                );
                return;
              }
              body = {
                'data': {'url': '/api/v1/listings/media/$uploads.png'},
              };
            }
            handler.resolve(
              Response(requestOptions: request, data: body, statusCode: 200),
            );
          },
        ),
      );
      final repository = ApiListingsRepository(
        dio: dio,
        readImage: (_) =>
            Future.value(Uint8List.fromList([255, 216, 255, 224])),
      );
      ListingDraft? partial;
      try {
        await repository.publish(
          const ListingDraft(images: ['/a.jpg', '/b.jpg']),
          null,
        );
        fail('Expected second upload to fail');
      } on ListingSaveException catch (error) {
        partial = error.draft;
      }
      expect(partial.id, 'new');
      expect(partial.status, ListingStatus.pending);
      expect(
        partial.images.first,
        'http://localhost:3000/api/v1/listings/media/1.png',
      );
      failUpload = false;
      final published = await repository.publish(partial, null);
      expect(calls.where((call) => call == 'POST /listings'), hasLength(1));
      expect(calls, contains('PUT /listings/new'));
      expect(calls.where((call) => call.contains('drafts')), isEmpty);
      expect(uploads, 3);
      expect(published.status, ListingStatus.pending);
      expect(published.images, hasLength(2));
    },
  );

  test('publish reports flagged content, resend with acceptFlags', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
    final bodies = <Object?>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          if (request.path == '/listings') {
            bodies.add(request.data);
            final accepted = (request.data as Map)['acceptFlags'] == true;
            if (!accepted) {
              handler.reject(
                DioException(
                  requestOptions: request,
                  type: DioExceptionType.badResponse,
                  response: Response(
                    requestOptions: request,
                    statusCode: 409,
                    data: {
                      'code': 'CONTENT_FLAGGED',
                      'details': {
                        'flags': [
                          {'code': 'CONTACT', 'match': '0912 345 678'},
                        ],
                      },
                    },
                  ),
                ),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 201,
                data: {
                  'data': {'id': 'new', 'status': 'PENDING', 'images': []},
                },
              ),
            );
            return;
          }
          handler.resolve(
            Response(requestOptions: request, data: {'success': true}),
          );
        },
      ),
    );
    final repository = ApiListingsRepository(dio: dio);
    const draft = ListingDraft(
      title: 'Ghế gỗ',
      description: 'Gọi 0912 345 678',
    );
    try {
      await repository.publish(draft, null);
      fail('Expected CONTENT_FLAGGED');
    } on ListingSaveException catch (error) {
      final flags = error.contentFlags!;
      expect(flags.single.code, 'CONTACT');
      expect(flags.single.match, '0912 345 678');
      expect(error.duplicate, isNull);
    }
    final published = await repository.publish(draft, null, acceptFlags: true);
    expect(published.status, ListingStatus.pending);
    expect((bodies.first as Map).containsKey('acceptFlags'), false);
    expect((bodies.last as Map)['acceptFlags'], true);
  });
}
