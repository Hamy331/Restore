import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restore/services/media_picker_service.dart';

import '../../bloc/partner_program/partner_program_cubit.dart';
import '../../repositories/partner_program_repository.dart';
import 'partner_program_mobile_view.dart';

/// Route `/partner`: Đối tác RoundStore của tôi. Người bán Professional gửi
/// giấy phép kinh doanh, mã số thuế và chính sách bảo hành / đổi trả; admin
/// duyệt thì có nhãn Đối tác, chính sách hiện trên tin và được thuê poster.
class PartnerProgramView extends StatelessWidget {
  const PartnerProgramView({super.key, this.repository, this.picker});

  static const String path = '/partner';

  /// Thay nguồn dữ liệu / bộ chọn ảnh khi test
  final PartnerProgramRepository? repository;
  final MediaPickerService? picker;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        PartnerProgramCubit(repository ?? PartnerProgramRepository())..load(),
    child: PartnerProgramMobileView(picker: picker),
  );
}
