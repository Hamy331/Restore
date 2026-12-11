import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:restore/core/constants/app_colors.dart';

/// Icon nét mảnh một màu cho danh mục con, cùng bộ Lucide với phần còn lại của app.
/// Id danh mục con lấy từ seed backend; id mới chưa có ở đây dùng icon chung.
const Map<String, IconData> _subcategoryIcons = {
  // Xe cộ
  'o-to': LucideIcons.car,
  'xe-may': LucideIcons.bike,
  'xe-tai': LucideIcons.truck,
  'xe-dap': LucideIcons.bike,
  'phuong-tien-khac': LucideIcons.tractor,
  'phu-tung-xe': LucideIcons.wrench,
  // Đồ điện tử
  'dien-thoai': LucideIcons.smartphone,
  'may-tinh-bang': LucideIcons.tablet,
  'laptop': LucideIcons.laptop,
  'may-tinh-de-ban': LucideIcons.monitor,
  'may-anh': LucideIcons.camera,
  'tivi-am-thanh': LucideIcons.tv,
  'thiet-bi-deo': LucideIcons.watch,
  'phu-kien': LucideIcons.mouse,
  'linh-kien': LucideIcons.cpu,
  // Thú cưng
  'ga': LucideIcons.egg,
  'cho': LucideIcons.dog,
  'chim': LucideIcons.bird,
  'meo': LucideIcons.cat,
  'thu-cung-khac': LucideIcons.package,
  'phu-kien-thuc-an': LucideIcons.bone,
  // Đồ gia dụng, nội thất
  'tu-lanh': LucideIcons.refrigerator,
  'may-lanh': LucideIcons.snowflake,
  'may-giat': LucideIcons.washingMachine,
  'ban-ghe': LucideIcons.armchair,
  'tu-ke': LucideIcons.archive,
  'giuong-nem': LucideIcons.bed,
  'bep-do-dien': LucideIcons.microwave,
  'dung-cu-bep': LucideIcons.utensils,
  'quat': LucideIcons.fan,
  'den': LucideIcons.lamp,
  'cay-canh-trang-tri': LucideIcons.sprout,
  'thiet-bi-ve-sinh': LucideIcons.bath,
  'gia-dung-khac': LucideIcons.sofa,
  // Văn phòng, sở thích
  'do-dung-van-phong': LucideIcons.briefcase,
  'do-chuyen-dung': LucideIcons.wheat,
  'nhac-cu': LucideIcons.guitar,
  'sach': LucideIcons.book,
  'the-thao-da-ngoai': LucideIcons.tent,
  'do-suu-tam': LucideIcons.gem,
  'thiet-bi-game': LucideIcons.gamepad2,
  'so-thich-khac': LucideIcons.package,
  // Thời trang
  'quan-ao': LucideIcons.shirt,
  'dong-ho': LucideIcons.watch,
  'giay-dep': LucideIcons.footprints,
  'tui-xach': LucideIcons.shoppingBag,
  'nuoc-hoa': LucideIcons.sparkles,
  'phu-kien-thoi-trang': LucideIcons.gem,
  // Mẹ và bé
  'me-va-be': LucideIcons.baby,
};

/// Ô vuông nền xám nhạt chứa icon, dùng ở đầu dòng danh mục con
class SubcategoryIcon extends StatelessWidget {
  const SubcategoryIcon({super.key, required this.subcategoryId});

  final String subcategoryId;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        _subcategoryIcons[subcategoryId] ?? LucideIcons.tag,
        size: 20,
        color: AppColors.textPrimary,
      ),
    );
  }
}
