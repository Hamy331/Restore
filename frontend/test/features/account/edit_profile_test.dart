import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:restore/l10n/app_localizations.dart';
import 'package:restore/core/network/media_url.dart';
import 'package:restore/features/account/bloc/user_profile/user_profile_cubit.dart';
import 'package:restore/features/account/models/profile_models.dart';
import 'package:restore/features/account/views/account/account_mobile_view.dart';
import 'package:restore/features/account/bloc/account_listings/account_listings_cubit.dart';
import 'package:restore/features/account/repositories/account_listings_repository.dart';
import 'package:restore/features/auth/bloc/auth/auth_bloc.dart';
import 'package:restore/features/auth/bloc/auth/auth_event.dart';
import 'package:restore/features/auth/bloc/auth/auth_state.dart';
import 'package:restore/data/models/user_model.dart';
import 'package:restore/features/auth/repositories/auth_repository.dart';
import 'package:restore/features/account/repositories/profile_repository.dart';
import 'package:restore/features/account/views/change_password/change_password_view.dart';
import 'package:restore/features/account/views/edit_profile/edit_profile_view.dart';
import 'package:restore/features/account/views/edit_profile/edit_profile_mobile_view.dart'
    show ProfileAddressPicker;
import 'package:restore/data/models/administrative_unit_model.dart';
import 'package:restore/features/location/models/address_info.dart';
import 'package:restore/services/image_upload_service.dart';
import 'package:restore/services/media_picker_service.dart';

import '../../shared/image_crop_test.dart' show testPng;

const _profile = ProfileData(
  id: 'shop-samsung',
  fullName: 'Samsung Store',
  username: 'samsung',
  followerCount: 0,
  followingCount: 0,
  ratingAverage: 0,
  avatarUrl: 'http://localhost:3000/api/v1/media/avatars/a.png',
  bio: 'Galaxy chính hãng',
  email: 'seller@example.test',
  phone: '0900000000',
);

class _FakeRepository implements ProfileRepository {
  Map<String, dynamic>? saved;
  String? error;
  ProfileData profile = _profile;
  Completer<ProfileData>? pendingRead;

  @override
  Future<ProfileData> getMe() async =>
      pendingRead == null ? profile : await pendingRead!.future;

  @override
  Future<ProfileData> getUser(String id) async => profile;

  @override
  Future<ProfileData> update(Map<String, dynamic> changes) async {
    if (error != null) throw ProfileUpdateException(error!);
    saved = changes;
    profile = profile.copyWith(
      fullName: changes['fullName'] as String?,
      username: changes['username'] as String?,
      bio: changes['bio'] as String?,
      avatarUrl: resolveMediaUrl(changes['avatarUrl'] as String?),
      clearAvatar:
          changes.containsKey('avatarUrl') && changes['avatarUrl'] == null,
      // Như backend: trả địa chỉ kèm tên tỉnh, phường
      address: changes['address'] is Map
          ? profileAddressFromJson({
              ...changes['address'] as Map,
              'provinceName': 'Thành phố Hồ Chí Minh',
              'wardName': 'Phường Thủ Dầu Một',
            })
          : null,
    );
    return profile;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUploader extends ImageUploadService {
  _FakeUploader() : super(dio: Dio());
  int? uploadedBytes;
  ImagePurpose? purpose;

  @override
  Future<String> uploadBytes(
    List<int> bytes, {
    ImagePurpose purpose = ImagePurpose.feed,
  }) async {
    uploadedBytes = bytes.length;
    this.purpose = purpose;
    return '/api/v1/media/avatars/shop-samsung_new.png';
  }
}

class _FakePicker extends MediaPickerService {
  _FakePicker(this.path);
  final String path;
  MediaSource? source;

  @override
  Future<List<String>> pickImages({
    required MediaSource source,
    required int limit,
  }) async {
    this.source = source;
    return [path];
  }
}

class _SessionRepository extends Fake implements AuthRepository {
  UserModel? saved;
  final passwordChanges = <(String?, String)>[];
  @override
  Future<void> cacheProfile(UserModel user) async {
    saved = user;
  }

  @override
  Future<void> changePassword({
    String? currentPassword,
    required String newPassword,
  }) async => passwordChanges.add((currentPassword, newPassword));
}

/// Ứng dụng thật cấp AuthBloc trên cả router nên trang sửa hồ sơ cũng đọc được
Future<AuthBloc> _pumpPage(
  WidgetTester tester,
  UserProfileCubit cubit, {
  MediaPickerService? picker,
  _SessionRepository? session,
  ProfileAddressPicker? addressPicker,
}) async {
  final sessionRepository = session ?? _SessionRepository();
  final auth = AuthBloc(sessionRepository)
    ..add(
      LoggedIn(
        UserModel(
          id: _profile.id,
          fullName: _profile.fullName,
          email: 'seller@example.test',
          username: _profile.username,
          avatarUrl: _profile.avatarUrl,
        ),
      ),
    );
  addTearDown(auth.close);
  tester.view.physicalSize = const Size(420, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider(
              create: (_) =>
                  AccountListingsCubit(ApiAccountListingsRepository()),
            ),
          ],
          child: const Scaffold(body: AccountMobileView()),
        ),
      ),
      GoRoute(
        path: EditProfileView.path,
        builder: (_, _) => EditProfileView(
          cubit: cubit,
          picker: picker,
          addressPicker: addressPicker,
        ),
      ),
      GoRoute(
        path: ChangePasswordView.path,
        builder: (_, state) => ChangePasswordView(
          firstPassword: state.uri.queryParameters['first'] == '1',
          repository: sessionRepository,
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => BlocProvider.value(
        value: auth,
        child: MaterialApp.router(
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.tap(find.byTooltip('Chỉnh sửa trang'));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return auth;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('adds an address from private details and saves it', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final cubit = UserProfileCubit(repository, initial: _profile);
    addTearDown(cubit.close);
    AddressInfo? opened;
    var pickerCalls = 0;
    await _pumpPage(
      tester,
      cubit,
      addressPicker: (_, initial) async {
        pickerCalls++;
        opened = initial;
        return const AddressInfo(
          province: AdministrativeUnitModel(
            code: '79',
            name: 'Thành phố Hồ Chí Minh',
            level: AdministrativeLevel.province,
          ),
          ward: AdministrativeUnitModel(
            code: '25747',
            name: 'Phường Thủ Dầu Một',
            level: AdministrativeLevel.ward,
          ),
          streetAddress: '12 Lê Lợi ',
        );
      },
    );
    await tester.ensureVisible(find.text('Thông tin riêng tư'));
    await tester.tap(find.text('Thông tin riêng tư'));
    await _settle(tester);
    final row = find.byKey(const ValueKey('edit-profile-address-row'));
    await tester.ensureVisible(row);
    await _settle(tester);
    expect(
      find.descendant(of: row, matching: find.text('Chưa cung cấp')),
      findsOneWidget,
    );

    await tester.tap(find.text('Thêm địa chỉ'));
    await _settle(tester);
    expect(pickerCalls, 1);
    expect(opened, isNull, reason: 'chưa có địa chỉ để điền sẵn');
    expect(repository.saved, {
      'address': {
        'provinceCode': '79',
        'wardCode': '25747',
        'streetAddress': '12 Lê Lợi',
      },
    });
    expect(
      find.text('12 Lê Lợi, Phường Thủ Dầu Một, Thành phố Hồ Chí Minh'),
      findsOneWidget,
    );

    // Mở lại thì bộ chọn điền sẵn địa chỉ đã lưu
    await tester.tap(find.byKey(const ValueKey('edit-profile-address-update')));
    await _settle(tester);
    expect(opened?.ward.code, '25747');
    // Toast tự tắt
    await tester.pump(const Duration(seconds: 4));
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('private details mask the email', (tester) async {
    final cubit = UserProfileCubit(_FakeRepository(), initial: _profile);
    addTearDown(cubit.close);
    await _pumpPage(tester, cubit);
    // Mục Thông tin riêng tư đóng sẵn: mở ra mới thấy email
    final email = find.byKey(const ValueKey('edit-profile-email-row'));
    expect(email, findsNothing);
    await tester.ensureVisible(find.text('Thông tin riêng tư'));
    await tester.tap(find.text('Thông tin riêng tư'));
    await _settle(tester);
    await tester.ensureVisible(email);
    await _settle(tester);
    expect(find.text('se****er@example.test'), findsOneWidget);
    expect(find.text('seller@example.test'), findsNothing);
    expect(
      find.byKey(const ValueKey('edit-profile-become-shop')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a Google-only account sets a password from private details', (
    tester,
  ) async {
    final cubit = UserProfileCubit(
      _FakeRepository(),
      initial: _profile.copyWith(hasPassword: false),
    );
    addTearDown(cubit.close);
    final session = _SessionRepository();
    await _pumpPage(tester, cubit, session: session);
    await tester.ensureVisible(find.text('Thông tin riêng tư'));
    await tester.tap(find.text('Thông tin riêng tư'));
    await _settle(tester);
    final row = find.byKey(const ValueKey('edit-profile-password-row'));
    await tester.ensureVisible(row);
    await _settle(tester);
    expect(
      find.descendant(of: row, matching: find.text('Chưa đặt')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('edit-profile-password-change')),
    );
    await _settle(tester);
    // Chưa có mật khẩu: không hỏi mật khẩu hiện tại
    expect(find.byKey(const ValueKey('change-password-current')), findsNothing);
    await tester.enterText(
      find.byKey(const ValueKey('change-password-new')),
      'FirstPass1',
    );
    await tester.enterText(
      find.byKey(const ValueKey('change-password-confirm')),
      'FirstPass1',
    );
    await tester.tap(find.byKey(const ValueKey('change-password-submit')));
    await _settle(tester);
    expect(session.passwordChanges, [(null, 'FirstPass1')]);

    // Về Sửa hồ sơ, dòng Mật khẩu chuyển sang Đổi
    expect(cubit.state.profile!.hasPassword, isTrue);
    await tester.ensureVisible(row);
    await _settle(tester);
    expect(
      find.descendant(of: row, matching: find.text('Đổi')),
      findsOneWidget,
    );
    // Chờ toast báo thành công tự đóng
    await tester.pump(const Duration(seconds: 5));
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  test(
    'an older profile read cannot restore the previous avatar after saving',
    () async {
      final repo = _FakeRepository()..pendingRead = Completer<ProfileData>();
      final cubit = UserProfileCubit(repo, initial: _profile);
      final read = cubit.load();
      await cubit.update({'avatarUrl': null});
      repo.pendingRead!.complete(_profile);
      await read;
      expect(cubit.state.profile!.avatarUrl, isNull);
      expect((await repo.getUser(_profile.id)).avatarUrl, isNull);
      await cubit.close();
    },
  );
  testWidgets('picks a new avatar, crops it and saves it right away', (
    tester,
  ) async {
    final repository = _FakeRepository();
    final uploader = _FakeUploader();
    final cubit = UserProfileCubit(
      repository,
      uploader: uploader,
      initial: _profile,
    );
    addTearDown(cubit.close);
    final file = (await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('avatar');
      final file = File('${dir.path}/photo.png');
      await file.writeAsBytes(await testPng(900, 600));
      return file;
    }))!;
    addTearDown(() {
      // Windows có thể còn giữ file ảnh; thư mục tạm của hệ thống tự dọn sau
      try {
        file.parent.deleteSync(recursive: true);
      } on FileSystemException {
        // bỏ qua
      }
    });
    final picker = _FakePicker(file.path);
    final auth = await _pumpPage(tester, cubit, picker: picker);

    expect(find.text('Chỉnh sửa hồ sơ'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('edit-profile-avatar')));
    await _settle(tester);
    // Bảng chọn như các ứng dụng khác: chụp, chọn từ thư viện, xoá
    expect(find.text('Chụp ảnh'), findsOneWidget);
    expect(find.text('Xóa ảnh'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('profile-photo-gallery')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    // Đọc file ảnh và giải mã chạy thật: chờ tới khi màn cắt sẵn sàng
    for (var i = 0; i < 40; i++) {
      if (find.byKey(const ValueKey('image-crop-area')).evaluate().isNotEmpty) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(picker.source, MediaSource.gallery);
    // Màn cắt đơn giản: chỉ kéo và thu phóng
    expect(find.text('Căn chỉnh ảnh đại diện'), findsOneWidget);
    expect(find.byKey(const ValueKey('image-crop-fit')), findsNothing);
    await tester.drag(
      find.byKey(const ValueKey('image-crop-area')),
      const Offset(-60, 0),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('Dùng ảnh này'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await _settle(tester);
    expect(find.text('Căn chỉnh ảnh đại diện'), findsNothing);

    // Lưu ngay, không cần bấm Lưu thay đổi
    expect(uploader.purpose, ImagePurpose.avatar);
    expect(uploader.uploadedBytes, greaterThan(0));
    expect(repository.saved, {
      'avatarUrl': '/api/v1/media/avatars/shop-samsung_new.png',
    });
    expect(cubit.state.profile!.avatarUrl, repository.profile.avatarUrl);
    expect(
      (auth.state as AuthAuthenticated).user.avatarUrl,
      repository.profile.avatarUrl,
    );
    expect(find.text('Đã cập nhật ảnh đại diện'), findsOneWidget);
    expect(find.text('Chỉnh sửa hồ sơ'), findsOneWidget);

    // Đổi tên sau đó chỉ gửi phần chữ
    final name = find.byKey(const ValueKey('edit-profile-name'));
    await tester.ensureVisible(name);
    await tester.enterText(name, 'Samsung Official');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('edit-profile-save')));
    await _settle(tester);
    expect(repository.saved, {'fullName': 'Samsung Official'});
    expect(find.byType(AccountMobileView), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await _settle(tester);
  });

  testWidgets('removes the avatar right away', (tester) async {
    final repository = _FakeRepository();
    final cubit = UserProfileCubit(
      repository,
      uploader: _FakeUploader(),
      initial: _profile,
    );
    addTearDown(cubit.close);
    await _pumpPage(tester, cubit);
    await tester.tap(find.byKey(const ValueKey('edit-profile-avatar')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('profile-photo-remove')));
    await _settle(tester);
    expect(repository.saved, {'avatarUrl': null});
    expect(cubit.state.profile!.avatarUrl, isNull);
    expect(find.text('Đã xóa ảnh'), findsOneWidget);
    // Không còn ảnh thì bảng chọn không có dòng Xóa ảnh
    await tester.pump(const Duration(seconds: 5));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('edit-profile-avatar')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('profile-photo-remove')), findsNothing);
    expect(find.byKey(const ValueKey('profile-photo-camera')), findsOneWidget);
  });

  testWidgets('validates fields and shows a taken username', (tester) async {
    final repository = _FakeRepository()..error = 'USERNAME_TAKEN';
    final cubit = UserProfileCubit(
      repository,
      uploader: _FakeUploader(),
      initial: _profile,
    );
    addTearDown(cubit.close);
    await _pumpPage(tester, cubit);

    final name = find.byKey(const ValueKey('edit-profile-name'));
    final username = find.byKey(const ValueKey('edit-profile-username'));
    final save = find.byKey(const ValueKey('edit-profile-save'));
    await tester.ensureVisible(name);
    await tester.enterText(name, '  ');
    await tester.pump();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Nhập tên hiển thị.'), findsOneWidget);
    expect(repository.saved, isNull);

    await tester.enterText(name, 'Samsung');
    await tester.enterText(username, 'Bad Name');
    await tester.pump();
    await tester.tap(save);
    await tester.pump();
    expect(
      find.text(
        '3–30 ký tự: chữ thường, số, dấu chấm hoặc gạch dưới, có ít nhất một '
        'chữ cái; dấu chấm không đứng đầu, cuối hoặc liền nhau.',
      ),
      findsOneWidget,
    );
    expect(repository.saved, isNull);
    await tester.enterText(username, 'samsung.vn');
    await tester.pump();
    await tester.tap(save);
    await _settle(tester);
    expect(find.text('Tên người dùng đã được sử dụng.'), findsOneWidget);
    repository.error = null;
    await tester.tap(save);
    await _settle(tester);
    expect(repository.saved, {'fullName': 'Samsung', 'username': 'samsung.vn'});
    await tester.pump(const Duration(seconds: 5));
  });
}
