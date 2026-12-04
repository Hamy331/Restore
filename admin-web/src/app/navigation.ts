import { lazy } from 'react';

// Mỗi mục là một chunk riêng: trang đăng nhập và mục đầu tiên không phải tải cả bảng quản trị
const Dashboard = lazy(() =>
  import('../features/dashboard/Dashboard').then((m) => ({ default: m.Dashboard })),
);
const Audit = lazy(() => import('../features/audit/Audit').then((m) => ({ default: m.Audit })));
const Members = lazy(() =>
  import('../features/members/Members').then((m) => ({ default: m.Members })),
);
const Listings = lazy(() =>
  import('../features/listings/Listings').then((m) => ({ default: m.Listings })),
);
const Reports = lazy(() =>
  import('../features/reports/Reports').then((m) => ({ default: m.Reports })),
);
const Tickets = lazy(() =>
  import('../features/support/Tickets').then((m) => ({ default: m.Tickets })),
);
const Knowledge = lazy(() =>
  import('../features/knowledge/Knowledge').then((m) => ({ default: m.Knowledge })),
);
const Catalog = lazy(() =>
  import('../features/catalog/Catalog').then((m) => ({ default: m.Catalog })),
);
const Stores = lazy(() =>
  import('../features/commerce/Commerce').then((m) => ({ default: m.Stores })),
);
const Pricing = lazy(() =>
  import('../features/pricing/Pricing').then((m) => ({ default: m.Pricing })),
);
const Promotions = lazy(() =>
  import('../features/commerce/Commerce').then((m) => ({ default: m.Promotions })),
);
const HomeBanners = lazy(() =>
  import('../features/banners/HomeBanners').then((m) => ({ default: m.HomeBanners })),
);
const PartnerPosters = lazy(() =>
  import('../features/partners/PartnerPosters').then((m) => ({ default: m.PartnerPosters })),
);
const PartnerApplications = lazy(() =>
  import('../features/partners/PartnerApplications').then((m) => ({ default: m.PartnerApplications })),
);
const Ai = lazy(() => import('../features/ai/Ai').then((m) => ({ default: m.Ai })));

import {
  AppstoreOutlined,
  DollarOutlined,
  SafetyCertificateOutlined,
  FlagOutlined,
  ShoppingOutlined,
  RocketOutlined,
  TeamOutlined,
  ApartmentOutlined,
  CustomerServiceOutlined,
  ReadOutlined,
  HistoryOutlined,
  PictureOutlined,
  NotificationOutlined,
  IdcardOutlined,
  RobotOutlined,
} from '@ant-design/icons';

export const sections = [
  {
    key: 'dashboard',
    label: 'Tổng quan',
    group: '',
    icon: AppstoreOutlined,
    detail: 'Tình hình vận hành RoundStore',
    permission: 'admin:access',
    View: Dashboard,
  },
  {
    key: 'listings',
    label: 'Kiểm duyệt tin',
    group: 'Vận hành',
    icon: SafetyCertificateOutlined,
    detail: 'Xem xét nội dung và xử lý tin đăng.',
    permission: 'listing:moderate',
    View: Listings,
  },
  {
    key: 'partnerApplications',
    label: 'Hồ sơ Đối tác',
    group: 'Vận hành',
    icon: IdcardOutlined,
    detail: 'Đối chiếu giấy phép kinh doanh của người bán Professional để cấp tư cách Đối tác RoundStore.',
    permission: 'listing:moderate',
    View: PartnerApplications,
  },
  {
    key: 'partnerPosters',
    label: 'Poster Đối tác',
    group: 'Vận hành',
    icon: NotificationOutlined,
    detail: 'Duyệt poster quảng cáo Đối tác thuê trên trang chủ.',
    permission: 'banner:manage',
    View: PartnerPosters,
  },
  {
    key: 'reports',
    label: 'Báo cáo vi phạm',
    group: 'Vận hành',
    icon: FlagOutlined,
    detail: 'Xem xét báo cáo từ người dùng về tin đăng và tài khoản.',
    permission: 'user:manage',
    View: Reports,
  },
  {
    key: 'stores',
    label: 'Đơn gói Business',
    group: 'Vận hành',
    icon: ShoppingOutlined,
    detail: 'Đối soát đơn mua gói Business.',
    permission: 'store:order-manage',
    View: Stores,
  },
  {
    key: 'pricing',
    label: 'Gói và giá bán',
    group: 'Vận hành',
    icon: DollarOutlined,
    detail: 'Chỉnh giá gói Business, người bán Professional, poster Đối tác, giá dịch vụ và hạn mức đăng tin.',
    permission: 'store:order-manage',
    View: Pricing,
  },
  {
    key: 'promotions',
    label: 'Đẩy tin',
    group: 'Vận hành',
    icon: RocketOutlined,
    detail: 'Quản lý gói đẩy tin.',
    permission: 'promotion:manage',
    View: Promotions,
  },
  {
    key: 'members',
    label: 'Thành viên',
    group: 'Quản lý',
    icon: TeamOutlined,
    detail: 'Tra cứu thông tin và trạng thái tài khoản thành viên.',
    permission: 'user:manage',
    View: Members,
  },
  {
    key: 'catalog',
    label: 'Danh mục',
    group: 'Quản lý',
    icon: ApartmentOutlined,
    detail: 'Quản lý danh mục và tình trạng sản phẩm khi đăng tin.',
    permission: 'catalog:manage',
    View: Catalog,
  },
  {
    key: 'banners',
    label: 'Banner trang chủ',
    group: 'Nội dung & hỗ trợ',
    icon: PictureOutlined,
    detail: 'Quản lý banner hiển thị trên trang chủ ứng dụng.',
    permission: 'banner:manage',
    View: HomeBanners,
  },
  {
    key: 'tickets',
    label: 'Hỗ trợ',
    group: 'Nội dung & hỗ trợ',
    icon: CustomerServiceOutlined,
    detail: 'Theo dõi và phản hồi yêu cầu hỗ trợ của người dùng.',
    permission: 'content:manage',
    View: Tickets,
  },
  {
    key: 'knowledge',
    label: 'Kho tri thức',
    group: 'Nội dung & hỗ trợ',
    icon: ReadOutlined,
    detail: 'Quản lý tài liệu và chỉ mục tìm kiếm của trợ lý.',
    permission: 'content:manage',
    View: Knowledge,
  },
  {
    key: 'ai',
    label: 'AI',
    group: 'Hệ thống',
    icon: RobotOutlined,
    detail: 'Chi phí, hiệu quả và công tắc của AI soạn tin, trợ lý AI, AI duyệt tin.',
    permission: 'ai:manage',
    View: Ai,
  },
  {
    key: 'audit',
    label: 'Nhật ký quản trị',
    group: 'Hệ thống',
    icon: HistoryOutlined,
    detail: 'Tra cứu thao tác của quản trị viên để đối soát.',
    permission: 'admin:access',
    View: Audit,
  },
];
