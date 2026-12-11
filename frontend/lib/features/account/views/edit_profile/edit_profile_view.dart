import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/media_picker_service.dart';
import '../../bloc/user_profile/user_profile_cubit.dart';
import 'edit_profile_mobile_view.dart';

/// Trang chỉnh sửa hồ sơ (ảnh đại diện, ảnh bìa, tên, tên người dùng, giới
/// thiệu). Dùng chung [UserProfileCubit] của tab Tài khoản để lưu xong là cập
/// nhật ngay.
class EditProfileView extends StatelessWidget {
  const EditProfileView({
    super.key,
    required this.cubit,
    this.picker,
    this.addressPicker,
  });

  static const String path = '/profile/edit';

  final UserProfileCubit cubit;
  final MediaPickerService? picker;
  final ProfileAddressPicker? addressPicker;

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: cubit,
    child: EditProfileMobileView(picker: picker, addressPicker: addressPicker),
  );
}
