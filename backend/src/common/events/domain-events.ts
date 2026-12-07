import type { Prisma } from '@prisma/client';

/**
 * Sự kiện nghiệp vụ giữa các module. Module phát sự kiện không cần biết ai nghe
 * (VD notifications nghe để ghi thông báo), nên không phải import ngược module đó.
 *
 * Phát trong transaction thì truyền [tx]: người nghe ghi cùng transaction, nghiệp vụ lỗi thì
 * không có gì được ghi. Phát ngoài transaction: lỗi của người nghe chỉ ghi log, không làm hỏng nghiệp vụ.
 */
export type DomainEvents = {
  /** Job hiện tin hẹn ngày đăng (1.7) */
  'listing.published': ListingRef;
  /** Job nhắc tin sắp hết hạn (1.8): còn [daysLeft] ngày (làm tròn lên), hết hạn lúc [expiresAt] */
  'listing.expiring': ListingRef & { expiresAt: Date; daysLeft: number };
  /** Job ẩn tin hết thời gian hiển thị (1.9) */
  'listing.expired': ListingRef & { expiresAt: Date };
  /** Đơn nạp đã trả, đã cộng [credits] xu nạp + [bonus] xu tặng (2.1) */
  /** plan: đơn trả gói Business bằng QR, gói được kích hoạt bằng số xu vừa cộng */
  'credit.topupPaid': TopupRef & { credits: number; bonus: number; plan?: { packageId: string; periodMonths: number; autoRenew: boolean } };
  /** Đơn nạp thất bại trên cổng hoặc quá 15 phút chưa trả (2.2) */
  'credit.topupFailed': TopupRef & { status: 'FAILED' | 'EXPIRED' };
  /** Job nhắc xu tặng sắp hết hạn: [amount] xu hết hạn sớm nhất lúc [expiresAt] (2.4) */
  'credit.bonusExpiring': { userId: string; amount: number; expiresAt: Date; daysLeft: number };
  /** Tin bắt đầu được đẩy / lên Hot sale (2.5) */
  'promotion.started': ListingRef & PromotionRef;
  /** Job: lượt đẩy tin / Hot sale đã hết, không có lượt cùng loại nối tiếp (2.6) */
  'promotion.ended': ListingRef & PromotionRef;
  /** Admin từ chối đơn mua gói cửa hàng (2.7) */
  'order.rejected': { userId: string; orderId: string; kind: 'STORE_ORDER'; packageName: string;
    listingId: string | null; listingTitle: string | null; reason: string };
  /** Mua / gia hạn / nâng cấp gói cửa hàng xong (2.8); AUTO_RENEW: job tự gia hạn khi hết hạn */
  'plan.activated': PlanRef & { mode: 'NEW' | 'RENEW' | 'UPGRADE' | 'ORDER' | 'AUTO_RENEW' };
  /** Job nhắc gói cửa hàng sắp hết hạn (2.9); autoRenew: sẽ tự trừ xu gia hạn */
  'plan.expiring': PlanRef & { daysLeft: number; autoRenew?: boolean };
  /** Job không tự gia hạn được (thiếu xu / gói ngừng bán): đã tắt tự gia hạn, tài khoản về Miễn phí */
  'plan.renewFailed': PlanRef & { reason: 'NOT_ENOUGH_CREDITS' | 'UNAVAILABLE'; required: number; missing: number };
  /** Job: gói cửa hàng đã hết hạn, tài khoản về gói Cá nhân (2.9) */
  'plan.expired': PlanRef;
  /** Admin duyệt / từ chối poster của Đối tác (2.10); refunded = số xu đã hoàn khi từ chối */
  'poster.reviewed': { ownerId: string; posterId: string; title: string; imageUrl: string | null; approved: boolean;
    reason: string | null; note: string | null; refunded: number };
  /** Admin duyệt / từ chối hồ sơ Đối tác; note = lý do từ chối */
  'partner.reviewed': {
    userId: string; applicationId: string; approved: boolean; note: string | null;
    /** Thu hồi tư cách Đối tác đã duyệt; [refunded] là xu hoàn từ poster chưa chạy */
    revoked?: boolean; refunded?: number;
  };
  /** Tin mới khớp các thông báo "Báo khi có hàng" và đang hiển thị (3.1); mỗi người nhận một dòng (điểm cao nhất) */
  'wantedAlert.matched': ListingRef & { matches: { userId: string; alertId: string; keywords: string }[] };
  /** Tin nhắn chat mới (3.2): chỉ push, không ghi trang Thông báo */
  'chat.messageSent': { conversationId: string; messageId: string; senderId: string; text: string };
  /** Có người theo dõi tôi (3.4) */
  'user.followed': { followerId: string; followingId: string };
  /** Có người lưu tin (3.5) */
  'listing.favorited': { userId: string; listingId: string };
  /** Người bán đánh dấu đã bán / đã trao đổi (3.7) */
  'listing.sold': ListingRef & { exchanged: boolean };
  /** Bảng tin: thích bài, thích bình luận, bình luận / trả lời (3.8) */
  'feed.postLiked': { userId: string; postId: string };
  'feed.commentLiked': { userId: string; commentId: string };
  'feed.commented': { userId: string; postId: string; commentId: string; parentId: string | null; text: string };
};

export type TopupRef = { userId: string; orderId: string; code: string };
export type PromotionRef = { promotionId: string; kind: 'BUMP' | 'FEATURED'; days: number; startsAt: Date; endsAt: Date };
export type PlanRef = { userId: string; packageId: string; planName: string; endsAt: Date };

export type ListingRef = { listingId: string; ownerId: string; title: string; image: string | null };

export type DomainEvent = keyof DomainEvents;
type Handler<K extends DomainEvent> = (payload: DomainEvents[K], tx?: Prisma.TransactionClient) => Promise<void>;

const handlers = new Map<DomainEvent, Handler<never>[]>();

/** Đăng ký nghe một sự kiện (gọi trong index.ts của module nghe) */
export function on<K extends DomainEvent>(event: K, handler: Handler<K>) {
  const list = handlers.get(event) ?? [];
  if (!list.includes(handler as Handler<never>)) list.push(handler as Handler<never>);
  handlers.set(event, list);
}

/** Phát sự kiện, chờ mọi người nghe chạy xong */
export async function emit<K extends DomainEvent>(event: K, payload: DomainEvents[K], tx?: Prisma.TransactionClient) {
  for (const handler of (handlers.get(event) ?? []) as Handler<K>[]) {
    if (tx) {
      await handler(payload, tx);
      continue;
    }
    try {
      await handler(payload);
    } catch (error) {
      console.error(`[events] ${event} handler failed`, error);
    }
  }
}

