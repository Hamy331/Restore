import { createHash, randomUUID } from 'node:crypto';
import { putObject, removeObject, contentTypeOf } from '../../../services/storage.service.js';
import { imageExtension } from '../../media/services/media.service.js';
import { Prisma } from '@prisma/client';
import { isOnline, publish } from './chat.events.js';
import * as repository from '../repositories/chat.repository.js';
import { AppError } from '../../../common/errors/app-error.js';
import { assertVerifiedPhone } from '../../../common/auth/phone-verification.js';

import { prisma } from '../../../lib/prisma.js';
import { parseId } from '../chat.validator.js';
import { effectiveOfferStatus, reviewDeadline } from './trade.rules.js';


export const startConversation = async (selfId: string, body: unknown) => {
  const input = body && typeof body === 'object' ? (body as Record<string, unknown>) : {};
  // Nhắn từ trang tin mà app chỉ gửi listingId: người nhận là người đăng tin; còn lại gửi recipientId
  let recipientId: string;
  if (input.recipientId === undefined && input.listingId !== undefined) {
    const owner = await repository.findListingOwner(parseId(input.listingId, 'listingId'));
    if (!owner) throw new AppError(404, 'LISTING_NOT_FOUND', 'Không tìm thấy tin đăng.');
    recipientId = owner.ownerId;
  } else {
    recipientId = parseId(input.recipientId, 'recipientId');
  }
  if (recipientId === selfId) throw new AppError(422, 'SELF_CHAT', 'Không thể nhắn tin cho chính mình.');
  const recipient = await repository.findRecipient(recipientId);
  if (!recipient || recipient.status !== 'ACTIVE') {
    throw new AppError(404, 'USER_NOT_FOUND', 'Không tìm thấy người nhận.');
  }
  await assertVerifiedPhone(selfId, { peerIds: [recipientId] });
  const listingId = input.listingId === undefined ? undefined : parseId(input.listingId, 'listingId');
  if (listingId) {
    const listing = await repository.findAvailableListing(listingId, recipientId);
    if (!listing) throw new AppError(404, 'LISTING_NOT_FOUND', 'Tin đăng không còn khả dụng.');
  }
  return repository.startThread(selfId, recipientId, listingId);
};

type Thread = Awaited<ReturnType<typeof repository.findThread>>;
function listingContext(context: Thread['contexts'][number] | undefined | null, selfId: string) {
  if (!context) return null;
  const { trade, listing } = context;
  if (!listing && !trade) return null;
  const now = new Date();
  const latest = context.offers[0];
  const offerStatus = latest ? effectiveOfferStatus(latest, now) : null;
  const pending = offerStatus === 'PENDING';
  const forSale = !!listing && listing.status === 'AVAILABLE' && listing.allowSale;
  const mine = trade?.reviews.find((r) => r.authorId === selfId);
  const other = trade?.reviews.find((r) => r.authorId !== selfId);
  const deadline = trade ? reviewDeadline(trade) : null;
  return {
    contextId: context.id,
    ...(listing && {
      product: repository.listingPreview(listing),
      listingStatus: listing.status,
      // Người mua trả giá được khi tin còn bán, chưa thống nhất và không có đề nghị đang chờ
      canOffer: listing.ownerId !== selfId && forSale && !trade && !pending,
      // Giá cố định: nút đề nghị là "Mua" (yêu cầu mua đúng giá đăng)
      fixedPrice: !listing.isNegotiable,
    }),
    title: trade?.title ?? listing!.title,
    seller: (trade?.sellerId ?? listing?.ownerId) === selfId,
    // open: có thể trả giá · offer: có đề nghị đang chờ · agreed: đã thống nhất · closed: tin hết bán
    stage: trade ? 'agreed' : pending ? 'offer' : forSale ? 'open' : 'closed',
    offer: latest
      ? {
          id: latest.id,
          amount: latest.amount.toString(),
          status: offerStatus,
          expiresAt: latest.expiresAt,
          createdAt: latest.createdAt,
        }
      : null,
    agreement: trade
      ? {
          price: trade.price.toString(),
          acceptedAt: trade.acceptedAt,
          deadline,
          // Đã công khai hoặc hết hạn: không gửi / sửa được nữa
          closed: !!trade.closedAt || deadline! <= now,
          published: !!mine?.publishedAt,
          // Chỉ nội dung đánh giá của chính mình (để sửa trước khi công khai)
          mine: mine ? { stars: mine.stars, comment: mine.comment, tags: mine.tags } : null,
          // Bên kia đã đánh giá (không lộ nội dung khi chưa công khai)
          otherReviewed: !!other,
        }
      : null,
    reviewed: !!mine,
  };
}

async function summaries(selfId: string, threads: Thread[]) {
  const stats = await repository.threadStats(
    selfId,
    threads.map((t) => t.id),
  );
  const counts = new Map(stats.map((s) => [s.id, s]));
  const messages = await repository.latestMessages(
    stats.flatMap((s) => (s.latest === null ? [] : [s.latest])),
  );
  const latest = new Map(messages.map((m) => [m.sequence, m]));
  return threads.map((row) => {
    const peer = row.members.find((m) => m.userId !== selfId)!;
    const stat = counts.get(row.id);
    const context = listingContext(row.contexts[0], selfId);
    return {
      id: row.id,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      ...(context && { listingContext: context }),
      hidden: row.members.some(m => m.userId === selfId && m.hidden),
      blockedByMe: row.members.some((m) => m.userId === selfId && m.blocked),
      blocked: row.members.some((m) => m.blocked),
      otherUser: { ...peer.user, isOnline: !row.members.some(m => m.blocked) && isOnline(peer.user.id) },
      lastMessage: latest.get(stat?.latest ?? 0) ?? null,
      unreadCount: stat?.unread ?? 0,
      // Nhãn "Đang thương lượng": tin còn bán và có đề nghị đang chờ người bán phản hồi
      negotiating: context?.stage === 'offer',
      // Người kia đã đọc tới tin nào: tin của mình có sequence <= số này là "Đã xem"
      otherReadSequence: peer.lastReadSequence,
    };
  });
}

export async function getConversation(selfId: string, id: string) {
  const root = await repository.threadFor(id, selfId);
  const row = await repository.findThread(root);
  if (root !== id) {
    const selected = await repository.findContext(id);
    row.contexts = selected ? [selected] : [];
  }
  return (await summaries(selfId, [row]))[0];
}
export const listConversations = async (selfId: string) =>
  summaries(selfId, await repository.findThreads(selfId));

export const listMessages = async (selfId: string, id: string, query: Record<string, unknown>) => {
  const root = await repository.threadFor(id, selfId);
  const limit = query.limit === undefined ? 30 : Number(query.limit);
  const before = query.before === undefined ? undefined : Number(query.before);
  const after = typeof query.after === 'string' && /^\d+$/.test(query.after) ? Number(query.after) : query.after === undefined ? undefined : NaN;
  if (
    (after !== undefined && (!Number.isSafeInteger(after) || after < 0 || before !== undefined)) ||
    !Number.isInteger(limit) ||
    limit < 1 ||
    limit > 100 ||
    (before !== undefined && (!Number.isInteger(before) || before < 1))
  ) {
    throw new AppError(422, 'INVALID_PAGINATION', 'Tham số phân trang không hợp lệ.');
  }
  const rows = await repository.findMessages(root, limit, before, query.media === '1', after);
  return {
    items: after === undefined ? rows.slice(0, limit).reverse() : rows.slice(0, limit),
    hasMore: rows.length > limit,
    ...(after === undefined
      ? { nextBefore: rows.length > limit ? rows[limit - 1].sequence : null }
      : { nextAfter: rows.length > limit ? rows[limit - 1].sequence : null }),
  };
};

export async function sendMessage(selfId: string, id: string, body: unknown) {
  const root = await repository.threadFor(id, selfId);
  const members = await repository.findMembers(root);
  await assertVerifiedPhone(selfId, { peerIds: members.map((member) => member.userId) });
  const input = body && typeof body === 'object' ? (body as Record<string, unknown>) : {};
  const clientId = parseId(input.clientId, 'clientId');
  const text = typeof input.text === 'string' ? input.text.trim() : '';
  if (!text || text.length > 2000)
    throw new AppError(422, 'INVALID_MESSAGE', 'Tin nhắn phải có 1–2000 ký tự.');
  let contextId: string | undefined;
  const offerPrice = input.offerPrice;
  if (
    offerPrice !== undefined &&
    (!Number.isSafeInteger(offerPrice) || (offerPrice as number) <= 0 || input.listingId === undefined)
  )
    throw new AppError(422, 'INVALID_OFFER', 'Giá đề nghị không hợp lệ.');
  if (input.listingId !== undefined || input.attachListing === true) {
    const listingId = input.listingId === undefined ? undefined : parseId(input.listingId, 'listingId');
    const context = await repository.findListingContext(root, id, listingId);
    if (!context) throw new AppError(409, 'LISTING_UNAVAILABLE', 'Không tìm thấy tin đang trao đổi.');
    contextId = context.id;
  }
  const duplicate = async () => {
    const message = await repository.findMessageByClientId(selfId, clientId);
    if (!message) return null;
    if (
      message.conversationId !== (contextId ?? root) ||
      message.text !== text ||
      message.mediaName ||
      !!message.listingPreview !== !!contextId
    )
      throw new AppError(409, 'CLIENT_ID_REUSED', 'Mã tin nhắn đã được sử dụng.');
    return { message, created: false };
  };
  const prior = await duplicate();
  if (prior) return prior;
  try {
    return {
      message: await repository.createMessage(
        root,
        selfId,
        clientId,
        text,
        contextId,
        undefined,
        offerPrice as number | undefined,
      ),
      created: true,
    };
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      const prior = await duplicate();
      if (prior) return prior;
    }
    throw error;
  }
}

export async function setPreference(userId: string, id: string, input: Record<string, unknown>) {
  const root = await repository.threadFor(id, userId);
  const data: { blocked?: boolean; hidden?: boolean } = {};
  if (typeof input.blocked === 'boolean') data.blocked = input.blocked;
  if (typeof input.hidden === 'boolean') data.hidden = input.hidden;
  if (!Object.keys(data).length) throw new AppError(422, 'INVALID_PREFERENCE', 'Thao tác không hợp lệ.');
  await prisma.$transaction(async (tx) => {
    await repository.lockThread(tx, root);
    await repository.updateMember(tx, root, userId, data);
  });
  return data;
}
export async function discussed(userId: string, id: string) {
  const root = await repository.threadFor(id, userId);
  const rows = await repository.findDiscussed(root);
  return rows.flatMap<{
    contextId: string;
    id: string;
    title: string;
    price: string | null;
    image: string | null;
  }>(({ id, listing, trade }) =>
    listing
      ? [{ contextId: id, ...repository.listingPreview(listing) }]
      : trade
        ? [
            {
              contextId: id,
              id: trade.listingId,
              title: trade.title,
              price: trade.price.toString(),
              image: trade.image,
            },
          ]
        : [],
  );
}
export const markRead = async (selfId: string, id: string, through?: number) =>
  repository.markRead(await repository.threadFor(id, selfId), selfId, through);
export const unreadCount = repository.totalUnread;

export const conversationMembers = async (id: string) => repository.findMembers(id);

// Serialize snapshots per recipient: a later badge update must not arrive first.
const deliveries = new Map<string, Promise<void>>();
export function publishChange(ids: string[], event: string, root: string, data: Record<string, unknown>) {
  for (const id of new Set(ids)) {
    if (!isOnline(id)) continue;
    const delivery = (deliveries.get(id) ?? Promise.resolve()).then(async () => {
      const [summary, unread] = await Promise.all([getConversation(id, root), unreadCount(id)]);
      publish([id], event, { ...data, threadId: root, summary, totalUnread: unread.count });
    }).catch(() => { publish([id], 'sync', {}); });
    deliveries.set(id, delivery);
    void delivery.finally(() => { if (deliveries.get(id) === delivery) deliveries.delete(id); });
  }
}
export const threadFor = repository.threadFor;

/** Tên tệp đính kèm của tin nhắn [messageId] trong cuộc trò chuyện [id] mà [userId] là thành viên */
export async function findMediaName(userId: string, id: string, messageId: unknown) {
  const root = await repository.threadFor(id, userId);
  const message = await repository.findMessageMedia(root, parseId(messageId, 'messageId'));
  return message?.mediaName ?? null;
}

export function attachmentExtension(bytes: Buffer) {
  if (!Buffer.isBuffer(bytes) || bytes.length === 0)
    throw new AppError(415, 'INVALID_MEDIA', 'Tệp không hợp lệ.');
  if (bytes.toString('ascii', 4, 8) === 'ftyp') {
    const brand = bytes.toString('ascii', 8, 12);
    if (brand === 'qt  ') return 'mov';
    if (/^(isom|iso[2-9]|mp4[12]|M4V |avc1)$/.test(brand)) return 'mp4';
  }
  if (
    bytes.subarray(0, 4).equals(Buffer.from([0x1a, 0x45, 0xdf, 0xa3])) &&
    bytes.subarray(0, 128).includes('webm')
  )
    return 'webm';
  return imageExtension(bytes);
}

export async function sendMedia(user: string, conversationId: string, rawClientId: unknown, bytes: Buffer) {
  const root = await repository.threadFor(conversationId, user);
  await assertVerifiedPhone(user, { peerIds: (await repository.findMembers(root)).map((member) => member.userId) });
  const clientId = parseId(rawClientId, 'clientId');
  const ext = attachmentExtension(bytes);
  const suffix = '_' + createHash('sha256').update(bytes).digest('hex') + '.' + ext;
  const findRetry = async () => {
    const existing = await repository.findMessageByClientId(user, clientId);
    if (existing && (existing.conversationId !== root || !existing.mediaName?.endsWith(suffix)))
      throw new AppError(409, 'CLIENT_ID_REUSED', 'Mã tin nhắn đã được sử dụng.');
    return existing;
  };
  const existing = await findRetry();
  if (existing) return { message: existing, created: false };

  const name = randomUUID() + suffix;
  await putObject('chat', name, bytes);
  let message;
  try {
    message = await repository.createMessage(
      root, user, clientId, contentTypeOf(name).startsWith('video/') ? 'Video' : 'Hình ảnh', undefined, name,
    );
  } catch (error) {
    await removeObject('chat', name);
    const retry = await findRetry();
    if (retry) return { message: retry, created: false };
    throw error;
  }
  publishChange((await repository.findMembers(root)).map((member) => member.userId), 'message.created', root, { message });
  return { message, created: true };
}
