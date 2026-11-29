import { Tabs } from 'antd';
import { Session } from '../../shared/api/session';
import { PromotionPackages } from './PromotionPackages';
import { Orders } from './Orders';

/** Đơn mua gói Business chờ đối soát; giá và thông số gói sửa ở mục Gói và giá bán */
export function Stores({ session }: { session: Session }) {
  return <Orders kind="store" session={session} />;
}
export function Promotions({ session }: { session: Session }) {
  return (
    <Tabs
      defaultActiveKey="orders"
      destroyOnHidden
      items={[
        {
          key: 'packages',
          label: 'Gói đẩy tin',
          children: <PromotionPackages session={session} />,
        },
        {
          key: 'orders',
          label: 'Lịch sử đơn cũ',
          children: <Orders kind="promotion" session={session} />,
        },
      ]}
    />
  );
}
