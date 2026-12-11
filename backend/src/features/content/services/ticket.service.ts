import { AppError } from '../../../common/errors/app-error.js';
import { audit } from '../../../common/audit/admin-audit.js';
import { ADMIN_PAGE_SIZE, changed } from '../../../common/validation/admin-input.js';
import { withQuotaTransaction } from '../../commerce/index.js';
import { isMediaUrl, MEDIA_PREFIX } from '../../media/services/media.service.js';
import { notify } from '../../notifications/services/notification.service.js';
import type { AdminTicketListQuery, AdminTicketReplyInput, PageQuery, TicketInput, TicketStatusInput } from '../content.dto.js';
import { PAGE_SIZE } from '../content.type.js';
import * as ticketRepository from '../repositories/ticket.repository.js';

/** Yêu cầu hỗ trợ của tôi kèm toàn bộ tin nhắn, cập nhật gần nhất trước */
export const listMine = (userId: string, { page }: PageQuery) =>
  ticketRepository.findMine(userId, (page - 1) * PAGE_SIZE, PAGE_SIZE);

/** Tạo yêu cầu; ảnh đính kèm phải là ảnh của chính người gửi trong khu support */
export function create(userId: string, { subject, content, images }: TicketInput) {
  if (images.some((image) => !isMediaUrl(image, 'support') || !image.startsWith(`${MEDIA_PREFIX}support/${userId}_`))) {
    throw new AppError(400, 'INVALID_TICKET_IMAGES', 'Ảnh đính kèm không hợp lệ.', 'images');
  }
  return ticketRepository.createWithMessage(userId, subject, content, images);
}

/** Trả lời yêu cầu đang mở của tôi */
export function reply(userId: string, id: string, content: string) {
  return withQuotaTransaction(async (tx) => {
    const ticket = await ticketRepository.findOpenOf(tx, id, userId);
    if (!ticket) throw new AppError(404, 'TICKET_NOT_FOUND', 'Không tìm thấy yêu cầu đang mở của bạn.');
    await ticketRepository.touch(tx, ticket.id);
    return ticketRepository.createUserMessage(tx, ticket.id, userId, content);
  });
}

/* ---------- Quản trị (/admin/tickets) ---------- */

/**
 * Yêu cầu đang chờ admin trả lời: còn mở và tin nhắn cuối là của người dùng.
 * Tin nhắn đã xếp cũ trước mới.
 */
export const awaitingAdmin = (ticket: { status: string; messages: { isAdmin: boolean }[] }) =>
  ticket.status === 'OPEN' && ticket.messages.at(-1)?.isAdmin === false;

/** Mọi yêu cầu hỗ trợ kèm tin nhắn, 25 mỗi trang; tìm theo tiêu đề / tên / email người gửi */
export async function listForAdmin({ page, status, q }: AdminTicketListQuery) {
  const [tickets, total] = await ticketRepository.findPage((page - 1) * ADMIN_PAGE_SIZE, ADMIN_PAGE_SIZE, status, q);
  const senders = new Map((await ticketRepository.findSenders([...new Set(tickets.map((t) => t.userId))])).map((u) => [u.id, u]));
  const items = tickets.map((ticket) => ({
    ...ticket,
    awaitingAdmin: awaitingAdmin(ticket),
    sender: senders.get(ticket.userId) ?? null,
  }));
  return { items, total, page };
}

/** Câu báo cho người gửi khi admin trả lời; app dựng câu theo type, đây là câu dự phòng */
export function repliedNotice(ticketId: string, subject: string, resolved: boolean) {
  return {
    type: 'SUPPORT_REPLIED' as const,
    title: 'RoundStore đã trả lời yêu cầu hỗ trợ',
    body: resolved
      ? `Yêu cầu "${subject}" đã có câu trả lời và được đánh dấu đã giải quyết.`
      : `Yêu cầu "${subject}" đã có câu trả lời. Bấm để xem.`,
    link: `/support/tickets/${ticketId}`,
    data: { ticketId, subject, resolved },
  };
}

/**
 * Admin trả lời yêu cầu đang mở (updatedAt phải khớp), ghi AdminAudit và báo người gửi.
 * resolve: đóng yêu cầu luôn trong cùng transaction, ghi thêm một dòng audit RESOLVED.
 */
export function adminReply(actorId: string, id: string, { content, expected, resolve }: AdminTicketReplyInput) {
  return withQuotaTransaction(async (tx) => {
    changed(await ticketRepository.touchOpenWhereVersion(tx, id, expected));
    const message = await ticketRepository.createAdminMessage(tx, id, actorId, content);
    await audit(tx, actorId, 'REPLY', 'TICKET', id, 'Phản hồi hỗ trợ');
    if (resolve) {
      await ticketRepository.resolve(tx, id);
      await audit(tx, actorId, 'RESOLVED', 'TICKET', id, 'Cập nhật trạng thái hỗ trợ');
    }
    const owner = await ticketRepository.findOwner(tx, id);
    if (owner) await notify({ userId: owner.userId, ...repliedNotice(id, owner.subject, resolve) }, tx);
    return message;
  });
}

/** Mở lại / đóng yêu cầu (updatedAt phải khớp), ghi AdminAudit */
export function setStatus(actorId: string, id: string, { status, expected }: TicketStatusInput) {
  return withQuotaTransaction(async (tx) => {
    changed(await ticketRepository.setStatusWhereVersion(tx, id, expected, status));
    await audit(tx, actorId, status, 'TICKET', id, 'Cập nhật trạng thái hỗ trợ');
    return { updated: true };
  });
}
