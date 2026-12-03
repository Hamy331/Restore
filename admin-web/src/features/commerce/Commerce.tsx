import { Session } from '../../shared/api/session';
import { PromotionPackages } from './PromotionPackages';
import { Orders } from './Orders';

/** Đơn mua gói Business chờ đối soát; giá và thông số gói sửa ở mục Gói và giá bán */
export function Stores({ session }: { session: Session }) {
  return <Orders session={session} />;
}
/** Gói đẩy tin; Bump và Spotlight mua bằng xu trên app nên không có đơn chờ duyệt */
export function Promotions({ session }: { session: Session }) {
  return <PromotionPackages session={session} />;
}
