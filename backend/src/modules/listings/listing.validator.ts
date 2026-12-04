import { isListingVideoUrl } from '../media/services/listing-video.service.js';
import { ListingCondition, ListingStatus, Prisma, SellerType } from '@prisma/client';
import { z } from 'zod';
import { AppError } from '../../common/errors/app-error.js';
import { choice, object, page, text, version } from '../../common/validation/admin-input.js';
import { idParam, int, oneOf, pageQuery, parse, str, strictBody } from '../../common/validation/schemas.js';
import { coordinates, listingLocation } from '../catalog/index.js';
import type { CategoryAttribute } from '../catalog/category-tree.js';
import { AI_COMPOSE_MAX_IMAGES } from './ai-compose.js';
import { normalizeTitle } from './listing-lifecycle.js';
import { FEED_FILTERS, MAX_IMAGES, MODERATION_ACTIONS, OWNER_STATUS_TARGETS } from './listing.type.js';

/*
 * Schema đầu vào của module listings.
 * Các hàm kiểm tra cũ (listingInput, listingFilters, validateAttributes) giữ nguyên logic và
 * thông báo lỗi; schema zod bọc chúng để dùng với validate().
 */

/* ---------- Nội dung tin (tạo, sửa, nháp) ---------- */

export function listingInput(value: unknown, draft = false) {
  const fail = (message: string, field?: string): never => { throw new AppError(400, draft ? 'INVALID_DRAFT' : 'INVALID_LISTING', message, field); };
  if (!value || typeof value !== 'object' || Array.isArray(value)) fail('Dữ liệu tin không hợp lệ.');
  const body = value as Record<string, unknown>;
  const allowed = ['videoUrl','title','description','price','condition','categoryId','subcategoryId','isNegotiable','allowSale','allowExchange','exchangeWish','sellerType','location','attributes','displayDays','startsAt','isFree','multipleUnits','meetUp','aiAssisted'];
  // Cờ của thao tác đăng (trả xu, vẫn đăng dù trùng, vẫn gửi dù bị gắn cờ nội dung): controller đọc riêng, không thuộc nội dung tin
  const flags = draft ? [] : ['payWithCredits', 'allowDuplicate', 'acceptFlags'];
  if (Object.keys(body).some((key) => !allowed.includes(key) && !flags.includes(key))) fail('Tin có trường không được hỗ trợ.');
  if (flags.some((key) => body[key] !== undefined && typeof body[key] !== 'boolean')) fail('Dữ liệu tin không hợp lệ.');
  const videoUrl = body.videoUrl;
  if (videoUrl !== undefined && videoUrl !== null && !isListingVideoUrl(videoUrl)) fail('Video không hợp lệ.', 'videoUrl');
  const title = body.title ?? '', description = body.description ?? '';
  if (typeof title !== 'string' || title.trim().length > 70 || (!draft && title.trim().length < 5)) fail('Tiêu đề cần từ 5 đến 70 ký tự.', 'title');
  // Mô tả không bắt buộc, tối đa 1500 ký tự
  if (typeof description !== 'string' || description.trim().length > 1500) fail('Mô tả tối đa 1500 ký tự.', 'description');
  const categoryId = body.categoryId == null || body.categoryId === '' ? null : body.categoryId;
  if ((categoryId !== null && (typeof categoryId !== 'string' || categoryId.length > 100)) || (!draft && !categoryId)) fail('Chọn danh mục hợp lệ.', 'categoryId');
  // Danh mục con: bắt buộc hay không và có thuộc danh mục cha không do assertPublishable xét theo metadata
  const subcategoryId = body.subcategoryId == null || body.subcategoryId === '' ? null : body.subcategoryId;
  if (subcategoryId !== null && (typeof subcategoryId !== 'string' || subcategoryId.length > 100)) fail('Chọn danh mục con hợp lệ.', 'subcategoryId');
  const condition = body.condition ?? null;
  // Tình trạng có thể trống (danh mục không hỏi tình trạng, VD thú cưng); bắt buộc hay không do assertPublishable xét theo danh mục
  if (condition !== null && (typeof condition !== 'string' || !Object.values(ListingCondition).includes(condition as ListingCondition))) fail('Tình trạng không hợp lệ.', 'condition');
  // Cờ của tin: cho tặng miễn phí, giá có trả giá được không, có nhiều món giống nhau, gặp mặt giao dịch
  const isFree = body.isFree ?? false, negotiable = body.isNegotiable ?? true;
  const multipleUnits = body.multipleUnits ?? false, meetUp = body.meetUp ?? true;
  if ([isFree, negotiable, multipleUnits, meetUp].some((flag) => typeof flag !== 'boolean')) fail('Dữ liệu tin không hợp lệ.');
  // Người bán đã dùng gợi ý của AI soạn tin; không gửi thì giữ nguyên giá trị đang lưu
  const aiAssisted = body.aiAssisted;
  if (aiAssisted !== undefined && typeof aiAssisted !== 'boolean') fail('Dữ liệu tin không hợp lệ.');
  // Tin cho tặng luôn là tin bán giá 0, không trao đổi
  const allowSale = isFree ? true : body.allowSale ?? true, allowExchange = isFree ? false : body.allowExchange ?? false;
  if (typeof allowSale !== 'boolean' || typeof allowExchange !== 'boolean' || (!allowSale && !allowExchange)) fail('Chọn bán hoặc trao đổi.');
  const rawPrice = isFree || body.price == null || body.price === '' ? '0' : String(body.price);
  if ((typeof body.price !== 'number' && typeof body.price !== 'string' && body.price != null) ||
      !/^(0|[1-9]\d{0,11})$/.test(rawPrice) || (!draft && allowSale && !isFree && rawPrice === '0')) fail('Giá VND không hợp lệ.', 'price');
  const exchangeWish = body.exchangeWish ?? '', sellerType = body.sellerType ?? 'PERSONAL';
  if (typeof exchangeWish !== 'string' || exchangeWish.trim().length > 200) fail('Mong muốn trao đổi tối đa 200 ký tự.', 'exchangeWish');
  if (sellerType !== 'PERSONAL' && sellerType !== 'BUSINESS') fail('Loại người bán không hợp lệ.', 'sellerType');
  const attributes = body.attributes ?? {};
  if (!attributes || typeof attributes !== 'object' || Array.isArray(attributes) ||
    Object.keys(attributes).length > 40 || JSON.stringify(attributes).length > 10000) fail('Thuộc tính không hợp lệ.', 'attributes');
  const location = listingLocation(body.location);
  if (!draft && !location) fail('Chọn địa chỉ giao dịch.', 'location');
  // Thời gian hiển thị: số ngày (null = số ngày miễn phí) và ngày hẹn bắt đầu (null = ngay khi duyệt); khoảng hợp lệ xét theo chuyên mục
  const displayDays = body.displayDays ?? null;
  if (displayDays !== null && (typeof displayDays !== 'number' || !Number.isInteger(displayDays) || displayDays < 1 || displayDays > 365)) {
    fail('Số ngày hiển thị không hợp lệ.', 'displayDays');
  }
  const rawStart = body.startsAt ?? null;
  const startsAt = typeof rawStart === 'string' && rawStart.length <= 40 ? new Date(rawStart) : null;
  if (rawStart !== null && (!startsAt || Number.isNaN(startsAt.getTime()))) fail('Ngày bắt đầu không hợp lệ.', 'startsAt');
  return { videoUrl: videoUrl as string | null | undefined, title: (title as string).trim(), description: (description as string).trim(), categoryId: categoryId as string | null,
    subcategoryId: categoryId ? subcategoryId as string | null : null,
    condition: condition as ListingCondition | null, price: allowSale ? rawPrice : '0',
    // Giá cố định (isNegotiable = false) chỉ có nghĩa với tin bán có giá
    isNegotiable: (allowSale as boolean) && !isFree && (negotiable as boolean), isFree: isFree as boolean,
    multipleUnits: multipleUnits as boolean, meetUp: meetUp as boolean, aiAssisted: aiAssisted as boolean | undefined,
    allowSale: allowSale as boolean, allowExchange: allowExchange as boolean,
    exchangeWish: allowExchange ? (exchangeWish as string).trim() : '', sellerType: sellerType as SellerType,
    attributes: attributes as Prisma.InputJsonObject,
    location: location ? JSON.parse(JSON.stringify(location)) as Prisma.InputJsonObject : Prisma.DbNull,
    displayDays: displayDays as number | null, startsAt };
}

/** Tin đầy đủ để đăng: bắt buộc danh mục (tình trạng xét theo danh mục trong assertPublishable) */
export function createInput(value: unknown) {
  const data = listingInput(value);
  return { ...data, categoryId: data.categoryId! };
}

/** Bản nháp: mọi trường đều có thể trống */
export const draftInput = (value: unknown) => listingInput(value, true);

/* ---------- Bộ lọc tìm kiếm ---------- */

/** Kiểu giao dịch của bộ lọc deal=buy,exchange */
export const DEAL_TYPES = ['buy', 'exchange'] as const;
export type DealType = (typeof DEAL_TYPES)[number];

/** Từ khoá đã bỏ dấu, chữ thường, tối đa 10 từ (VD "Ghế  gỗ!" → ["ghe", "go"]) */
export const searchWords = (q: string) => normalizeTitle(q).split(' ').filter(Boolean).slice(0, 10);

/** Từ khoá giữ dấu (chữ thường), cùng thứ tự với searchWords: từ nào gõ có dấu thì tìm đúng dấu */
export const exactSearchWords = (q: string) =>
  q.normalize('NFC').toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim().split(' ').filter(Boolean).slice(0, 10);

/** Tách giá trị query dạng "a,b" (hoặc lặp ?a=..&a=..), bỏ trùng và rỗng; null khi không phải chuỗi */
function csv(value: unknown): string[] | null {
  const items = Array.isArray(value) ? value : [value];
  if (items.some((item) => typeof item !== 'string' || item.length > 200)) return null;
  return [...new Set((items as string[]).flatMap((item) => item.split(',')).map((item) => item.trim()).filter(Boolean))];
}

/** "Đăng bởi": personal = Cá nhân, pro = Professional chưa là Đối tác, partner = Đối tác RoundStore */
export const SELLER_KINDS = ['personal', 'pro', 'partner'] as const;
export type SellerKind = (typeof SELLER_KINDS)[number];

/** Bộ lọc theo một thuộc tính: values (khớp một trong các giá trị) hoặc khoảng số min/max */
export type AttributeFilter = { key: string; values?: string[]; min?: number; max?: number };

/**
 * Query attrs: JSON {"brand":["Apple","Samsung"],"year":{"min":2015,"max":2020}}.
 * Chỉ kiểm tra cấu trúc; key không có trong danh mục thì đơn giản là không tin nào khớp.
 */
export function attributeFilterQuery(raw: unknown): AttributeFilter[] {
  if (raw === undefined || raw === '') return [];
  const fail = (): never => { throw new AppError(400, 'INVALID_QUERY', 'Bộ lọc thuộc tính không hợp lệ.'); };
  if (typeof raw !== 'string' || raw.length > 2000) fail();
  let parsed: unknown;
  try { parsed = JSON.parse(raw as string); } catch { fail(); }
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed) || Object.keys(parsed).length > 12) fail();
  const filters: AttributeFilter[] = [];
  for (const [key, value] of Object.entries(parsed as Record<string, unknown>)) {
    if (!/^[a-z][a-z0-9_]{0,39}$/.test(key)) fail();
    if (Array.isArray(value)) {
      if (value.length > 30 || value.some((item) => typeof item !== 'string' || !item || item.length > 60)) fail();
      if (value.length) filters.push({ key, values: [...new Set(value as string[])] });
      continue;
    }
    const range = value as { min?: unknown; max?: unknown } | null;
    if (!range || typeof range !== 'object' || Object.keys(range).some((name) => name !== 'min' && name !== 'max')) fail();
    const bound = (item: unknown) => {
      if (item == null) return undefined;
      if (typeof item !== 'number' || !Number.isFinite(item) || Math.abs(item) > 1e12) fail();
      return item as number;
    };
    const min = bound(range!.min), max = bound(range!.max);
    if (min !== undefined && max !== undefined && min > max) fail();
    if (min !== undefined || max !== undefined) filters.push({ key, ...(min !== undefined && { min }), ...(max !== undefined && { max }) });
  }
  return filters;
}

/**
 * Bộ lọc tìm kiếm tin đăng dùng chung cho GET /listings, tìm kiếm, gần bạn.
 * Query: q, categoryId, subcategoryId, attrs (xem attributeFilterQuery), seller (personal,pro,partner: Cá nhân / Professional / Đối tác), condition (một hoặc nhiều, cách nhau dấu phẩy), deal (buy,exchange),
 * minPrice, maxPrice, latitude + longitude (+ radiusKm), allowExchange, provinceCode, wardCode.
 * q được tách thành words (bỏ dấu, chữ thường): tin khớp khi tiêu đề chứa đủ mọi từ.
 */
export function listingFilters(query: Record<string, unknown>) {
  const q = query.q;
  const categoryId = query.categoryId;
  const minPrice = query.minPrice;
  const maxPrice = query.maxPrice;
  if (q !== undefined && (typeof q !== 'string' || q.trim().length > 100)) {
    throw new AppError(400, 'INVALID_QUERY', 'Từ khóa tìm kiếm không hợp lệ.');
  }
  if (categoryId !== undefined && (typeof categoryId !== 'string' || categoryId.length > 100)) {
    throw new AppError(400, 'INVALID_QUERY', 'Danh mục không hợp lệ.');
  }
  const conditions = query.condition === undefined ? [] : csv(query.condition);
  if (!conditions || conditions.some((item) => !Object.values(ListingCondition).includes(item as ListingCondition))) {
    throw new AppError(400, 'INVALID_QUERY', 'Tình trạng sản phẩm không hợp lệ.');
  }
  const deals = query.deal === undefined ? [] : csv(query.deal);
  if (!deals || deals.some((item) => !(DEAL_TYPES as readonly string[]).includes(item))) {
    throw new AppError(400, 'INVALID_QUERY', 'Kiểu giao dịch không hợp lệ.');
  }
  const subcategoryId = query.subcategoryId;
  if (subcategoryId !== undefined && (typeof subcategoryId !== 'string' || subcategoryId.length > 100)) {
    throw new AppError(400, 'INVALID_QUERY', 'Danh mục con không hợp lệ.');
  }
  const attributeFilters = attributeFilterQuery(query.attrs);
  const sellers = query.seller === undefined ? [] : csv(query.seller);
  if (!sellers || sellers.some((item) => !(SELLER_KINDS as readonly string[]).includes(item))) {
    throw new AppError(400, 'INVALID_QUERY', 'Người đăng không hợp lệ.');
  }
  for (const value of [minPrice, maxPrice]) {
    if (value !== undefined && (typeof value !== 'string' || !/^\d{1,12}$/.test(value))) {
      throw new AppError(400, 'INVALID_QUERY', 'Khoảng giá không hợp lệ.');
    }
  }
  if (minPrice !== undefined && maxPrice !== undefined && Number(minPrice) > Number(maxPrice)) {
    throw new AppError(400, 'INVALID_QUERY', 'Giá thấp nhất phải nhỏ hơn giá cao nhất.');
  }
  let nearby: {latitude:number;longitude:number;radius:number} | undefined;
  if (query.latitude != null || query.longitude != null) {
    if(typeof query.latitude!=='string' || typeof query.longitude!=='string' || !query.latitude.trim() || !query.longitude.trim()) throw new AppError(400,'INVALID_QUERY','Cần đủ tọa độ để tìm gần bạn.');
    const point=coordinates(Number(query.latitude),Number(query.longitude));
    const radius=query.radiusKm==null?5:Number(query.radiusKm);
    if(!Number.isFinite(radius)||radius<1||radius>100)throw new AppError(400,'INVALID_QUERY','Bán kính từ 1 đến 100 km.');
    nearby={...point,radius};
  }
  if(query.allowExchange!=null && query.allowExchange!=='true' && query.allowExchange!=='false')throw new AppError(400,'INVALID_QUERY','Bộ lọc trao đổi không hợp lệ.');
  // Khu vực của tin: mã tỉnh/thành hoặc phường/xã, so với location.provinceCode / wardCode
  for (const value of [query.provinceCode, query.wardCode]) {
    if (value !== undefined && (typeof value !== 'string' || !/^[\w-]{1,20}$/.test(value))) {
      throw new AppError(400, 'INVALID_QUERY', 'Khu vực không hợp lệ.');
    }
  }
  return {
    ...(nearby?{nearby}:{}), ...(query.allowExchange==='true'?{allowExchange:true}:{}),
    q: typeof q === 'string' ? q.trim() : '',
    words: typeof q === 'string' ? searchWords(q) : [],
    exactWords: typeof q === 'string' ? exactSearchWords(q) : [],
    categoryId: typeof categoryId === 'string' ? categoryId : '',
    // Danh mục con chỉ có nghĩa khi đã chọn danh mục cha
    subcategoryId: typeof categoryId === 'string' && typeof subcategoryId === 'string' ? subcategoryId : '',
    attributeFilters,
    sellers: sellers as SellerKind[],
    conditions: conditions as ListingCondition[],
    deals: deals as DealType[],
    minPrice: typeof minPrice === 'string' ? minPrice : null,
    maxPrice: typeof maxPrice === 'string' ? maxPrice : null,
    provinceCode: typeof query.provinceCode === 'string' ? query.provinceCode : '',
    wardCode: typeof query.wardCode === 'string' ? query.wardCode : '',
  };
}

/** Kiểm tra thuộc tính theo metadata của danh mục */
export function validateAttributes(values: Prisma.InputJsonObject, metadata: unknown, required: boolean) {
  const schema = (metadata as { attributes?: CategoryAttribute[] } | null)?.attributes ?? [];
  const fail = (key: string): never => { throw new AppError(400,'INVALID_ATTRIBUTES',`Thuộc tính ${key} không hợp lệ.`,key); };
  for (const key of Object.keys(values)) if (!schema.some((field) => field.key === key)) fail(key);
  for (const field of schema) {
    const value = values[field.key];
    if (value == null || value === '') { if (required && field.required && field.type !== 'boolean') fail(field.key); continue; }
    if (field.type === 'number' && (typeof value !== 'number' || !Number.isFinite(value) ||
      (field.min != null && value < field.min) || (field.max != null && value > field.max))) fail(field.key);
    if (field.type === 'boolean' && typeof value !== 'boolean') fail(field.key);
    if ((field.type === 'text' || field.type === 'select') && (typeof value !== 'string' || value.length > (field.maxLength ?? 200))) fail(field.key);
    if (field.type === 'select' && !field.options?.some((option) => option.value === value)) fail(field.key);
  }
}

/* ---------- Schema cho validate() ---------- */

/** Params `:id` = mã tin (không giới hạn độ dài, tin không có thì 404) */
export const listingIdParams = z.object({ id: z.string() });

/** `?refresh=1`: trang chi tiết tự tải lại ngầm (xem tin có bị bán, bị sửa), không phải lượt xem mới */
export const listingViewQuery = z
  .object({ refresh: z.enum(['0', '1']).optional() })
  .transform((query) => ({ refresh: query.refresh === '1' }));

/** Params `:shortId` = mã số ngắn của tin trong URL */
export const listingShortIdParams = z.object({ shortId: z.coerce.number().int().positive().max(2147483647) });

/** Params `:id` cho API lưu tin */
export const favoriteIdParams = idParam(64);

export const createListingBody = z.unknown().transform(createInput);
export const draftBody = z.unknown().transform(draftInput);

/** Body PATCH /:id/status: { status: AVAILABLE | HIDDEN | SOLD | EXCHANGED, payWithCredits?: boolean } */
export const statusBody = z.unknown().transform((body) => {
  const input = body as { status?: unknown; payWithCredits?: unknown } | undefined;
  const target = input?.status;
  if (typeof target !== 'string' || !OWNER_STATUS_TARGETS.includes(target as ListingStatus) ||
      !body || Object.keys(body).some((key) => key !== 'status' && key !== 'payWithCredits') ||
      (input?.payWithCredits !== undefined && typeof input?.payWithCredits !== 'boolean')) {
    throw new AppError(400, 'INVALID_STATUS', 'Trạng thái tin không hợp lệ.');
  }
  return { status: target as ListingStatus, payWithCredits: input?.payWithCredits === true };
});

/** Body POST /:id/extend: { days } số ngày hiển thị thêm (1-365); tối đa theo chuyên mục do service xét */
export const extendBody = z.unknown().transform((body) => {
  const days = (body as { days?: unknown } | undefined)?.days;
  if (typeof days !== 'number' || !Number.isInteger(days) || days < 1 || days > 365) {
    throw new AppError(400, 'INVALID_INPUT', 'Số ngày gia hạn không hợp lệ.', 'days');
  }
  return { days };
});

/** Body PATCH /:id/auto-extend: { enabled } */
export const autoExtendBody = z.unknown().transform((body) => {
  const enabled = (body as { enabled?: unknown } | undefined)?.enabled;
  if (typeof enabled !== 'boolean') throw new AppError(400, 'INVALID_INPUT', 'Thiếu enabled.', 'enabled');
  return { enabled };
});

/** Body POST /:id/feature: { packageId } là gói FEATURED đang bán */
/** Body POST /:id/boost: { days?: 1 | 3 | 7 } (mặc định 1 ngày) */
export const boostBody = z.unknown().transform((body) => {
  const days = (body as { days?: unknown } | undefined)?.days ?? 1;
  if (days !== 1 && days !== 3 && days !== 7) {
    throw new AppError(400, 'INVALID_INPUT', 'Thời gian đẩy tin chỉ là 1, 3 hoặc 7 ngày.', 'days');
  }
  return { days: days as 1 | 3 | 7 };
});

export const featureBody = z.unknown().transform((body) => {
  const packageId = (body as { packageId?: unknown } | undefined)?.packageId;
  if (typeof packageId !== 'string' || !packageId.trim() || packageId.length > 100) {
    throw new AppError(400, 'INVALID_PACKAGE', 'Gói tin ưu tiên không hợp lệ.');
  }
  return { packageId: packageId.trim() };
});

/**
 * Thứ tự ảnh mới cho PUT /:id/images: { images: string[] }, chỉ gồm ảnh tin đang có, không trùng.
 * Gọi trong service sau khi đã tìm thấy tin (tin không có thì 404 trước khi báo body sai).
 */
export function orderedImages(body: unknown, current: string[]): string[] {
  if (!body || typeof body !== 'object' || Object.keys(body).some((key) => key !== 'images')) {
    throw new AppError(400, 'INVALID_IMAGES', 'Danh sách ảnh không hợp lệ.');
  }
  const value = (body as { images?: unknown }).images;
  if (!Array.isArray(value) || value.length > MAX_IMAGES ||
      value.some((item) => typeof item !== 'string' || !current.includes(item)) ||
      new Set(value).size !== value.length) {
    throw new AppError(400, 'INVALID_IMAGES', 'Danh sách ảnh không hợp lệ.');
  }
  return value as string[];
}

/** Params `:filename` của ảnh tin */
export const mediaParams = z.object({ filename: z.string() });

/** Ảnh base64 gửi AI soạn tin: 5 MB ảnh gốc ≈ 6,7 triệu ký tự base64 */
const BASE64 = /^[A-Za-z0-9+/]*={0,2}$/;

/**
 * Body POST /listings/ai/compose: ảnh (1-3, base64), danh mục đã chọn, lời kể ngắn của người bán.
 * Danh mục con có hợp với danh mục cha không thì service xét theo metadata.
 */
export const aiComposeBody = z.object({
  categoryId: z.string().trim().min(1).max(64),
  subcategoryId: z.string().trim().min(1).max(64).nullish(),
  // Dài hơn AI_NOTE_MAX thì service cắt bớt
  note: z.string().max(1000).nullish(),
  images: z.array(z.object({
    mimeType: z.string().max(40),
    data: z.string().min(1).max(7_000_000).regex(BASE64),
  }).strict()).min(1).max(AI_COMPOSE_MAX_IMAGES),
}).strict();
export type AiComposeBody = z.output<typeof aiComposeBody>;

/** Params POST /listings/ai/compose/:id/applied */
export const composeIdParams = idParam(64);

function positiveInteger(value: unknown, fallback: number, max: number): number {
  if (value === undefined) return fallback;
  const parsed = typeof value === 'string' && /^[1-9]\d*$/.test(value) ? Number(value) : NaN;
  if (!Number.isSafeInteger(parsed) || parsed > max) {
    throw new AppError(400, 'INVALID_PAGINATION', 'Trang hoặc kích thước trang không hợp lệ.');
  }
  return parsed;
}

/** Query GET /mine: page, pageSize (1-100, mặc định 20), status? */
export const mineQuery = z.record(z.string(), z.unknown()).transform((query) => {
  const page = positiveInteger(query.page, 1, 1_000_000);
  const pageSize = positiveInteger(query.pageSize, 20, 100);
  const status = query.status;
  if (status !== undefined && (typeof status !== 'string' || !Object.values(ListingStatus).includes(status as ListingStatus))) {
    throw new AppError(400, 'INVALID_STATUS', 'Bộ lọc trạng thái không hợp lệ.');
  }
  return { page, pageSize, status: status as ListingStatus | undefined };
});

/** Query GET /listings/insights: kỳ cố định 7 ngày trọn vẹn */
export const insightsQuery = z.record(z.string(), z.unknown()).transform((query) => {
  const days = query.days === undefined ? 7 : Number(query.days);
  if (days !== 7) throw new AppError(400, 'INVALID_QUERY', 'Thống kê theo kỳ 7 ngày trọn vẹn.');
  return { days: days as 7 };
});

/** Body duyệt tin: { decision: APPROVED | REJECTED, reason?, updatedAt } */
export const decisionBody = z.unknown().transform((body) => {
  const { decision, reason, updatedAt } = (body ?? {}) as Record<string, unknown>;
  const expected = typeof updatedAt === 'string' ? new Date(updatedAt) : null;
  if (typeof decision !== 'string' || !['APPROVED', 'REJECTED'].includes(decision) || !expected || Number.isNaN(+expected) ||
      (decision === 'REJECTED' && (typeof reason !== 'string' || reason.trim().length < 5 || reason.length > 300))) {
    throw new AppError(400, 'INVALID_DECISION', 'Quyết định không hợp lệ.');
  }
  return { decision: decision as 'APPROVED' | 'REJECTED', reason: reason ?? '', expectedUpdatedAt: expected };
});

/**
 * Query GET /listings.
 * - newest:   mới nhất (tin được đẩy xếp trước). Bỏ qua tọa độ nếu có.
 * - nearby:   bắt buộc latitude + longitude, lọc trong radiusKm (mặc định 5) và xếp gần nhất trước.
 * - exchange: chỉ tin cho phép trao đổi.
 * Các bộ lọc tìm kiếm (q, categoryId, condition, deal, minPrice, maxPrice, provinceCode, wardCode, attr.<key>, attrMin.<key>, attrMax.<key>) dùng được với mọi filter.
 * sort=price_asc | price_desc xếp theo giá (tin chỉ trao đổi xếp cuối); giá trị khác giữ thứ tự feed
 * để tin được đẩy (FEATURED/BUMP) vẫn ưu tiên.
 */
export const feedQuery = z.record(z.string(), z.unknown()).transform((raw) => {
  const filter = parse(oneOf('filter', FEED_FILTERS, 'newest'), raw.filter);
  const pagination = parse(pageQuery({ defaultLimit: 10, maxLimit: 50 }), raw);
  const { nearby, allowExchange, ...search } = listingFilters(raw);
  const sort = parse(oneOf('sort', SEARCH_SORTS, 'newest'), raw.sort);

  if (filter === 'nearby' && !nearby) {
    throw new AppError(400, 'LOCATION_REQUIRED', 'Cần latitude và longitude để xem tin gần bạn.', 'location');
  }
  const filters = {
    ...search,
    ...(raw.ownerId !== undefined ? { ownerId: parse(z.string().trim().min(1).max(100), raw.ownerId) } : {}),
    // Trang hồ sơ: tab Đã bán (chỉ có tác dụng kèm ownerId)
    ...(raw.ownerId !== undefined && raw.sold === 'true' ? { soldOnly: true } : {}),
    ...(filter === 'nearby' || (filter !== 'newest' && nearby) ? { nearby } : {}),
    ...(filter === 'exchange' || allowExchange ? { allowExchange: true } : {}),
    // Trang Đối Tác RoundStore: chỉ tin của Đối tác
    ...(raw.partnerOnly === 'true' ? { partnerOnly: true } : {}),
  };
  return { filter, pagination, filters, sort: sort === 'price_asc' || sort === 'price_desc' ? sort : undefined };
});

/** Cách sắp xếp của trang kết quả tìm kiếm */
export const SEARCH_SORTS = ['relevance', 'newest', 'price_asc', 'price_desc', 'nearest'] as const;
export type SearchSort = (typeof SEARCH_SORTS)[number];

/**
 * Query GET /listings/search: bộ lọc chung + sort (mặc định relevance), page, limit (1-50, mặc định 10).
 * sort=nearest cần latitude + longitude; có tọa độ thì chỉ lấy tin trong radiusKm.
 */
export const searchQuery = z.record(z.string(), z.unknown()).transform((raw) => {
  const sort = parse(oneOf('sort', SEARCH_SORTS, 'relevance'), raw.sort);
  const pagination = parse(pageQuery({ defaultLimit: 10, maxLimit: 50 }), raw);
  const filters = listingFilters(raw);
  if (sort === 'nearest' && !filters.nearby) {
    throw new AppError(400, 'LOCATION_REQUIRED', 'Cần latitude và longitude để xếp tin gần nhất.', 'location');
  }
  return { sort, pagination, filters };
});

/** Query GET /listings/recommended */
export const recommendedQuery = z.object({
  limit: int('limit', { min: 1, max: 20, fallback: 10 }),
  page: int('page', { min: 1, max: 1000, fallback: 1 }),
  categoryId: z.string().max(100).optional().transform((value) => value?.trim() || undefined),
});

/** Query GET /listings/favorites: page, limit 1-100 (mặc định 20) */
export const favoritesQuery = pageQuery({ defaultLimit: 20, maxLimit: 100 });

/* ---------- Quản trị tin (/admin/listings), lỗi INVALID_ADMIN_INPUT / INVALID_QUERY như API cũ ---------- */

/** Query GET /admin/listings: status?, q? (1-100 ký tự, tìm trong tiêu đề), page */
export const adminListingQuery = z.record(z.string(), z.unknown()).transform((query) => ({
  status: query.status ? choice(query.status, Object.values(ListingStatus)) : undefined,
  /** Tìm trong tiêu đề, họ tên hoặc email người đăng */
  q: query.q ? text(query.q, 'q', 1, 100) : undefined,
  /** Gói đang dùng của người đăng; gói hết hạn tính là PERSONAL */
  tier: query.tier ? choice(query.tier, ['PERSONAL', 'BASIC', 'GROWING', 'PRO'] as const) : undefined,
  /** flagged=1: chỉ tin bị gắn cờ nội dung (số điện thoại, link, hàng cấm), tính cả bản sửa chờ duyệt */
  flagged: query.flagged === '1',
  /** offender=1: chỉ tin của người đăng tái phạm (từ 3 lần bị từ chối / gỡ trong 30 ngày) */
  offender: query.offender === '1',
  /** ai=1: chỉ tin AI nghi là hàng cấm (xem ảnh và nội dung lúc chờ duyệt), tính cả bản sửa chờ duyệt */
  ai: query.ai === '1',
  /** edit=PENDING: chỉ tin đã duyệt có bản sửa đang chờ duyệt */
  edit: query.edit ? choice(query.edit, ['PENDING'] as const) : undefined,
  page: page(query.page),
}));

/** Body POST /admin/listings/:id/decision */
/** Body POST /admin/banned-terms: term (2-60 ký tự), code CONTACT (liên hệ ngoài) | BANNED (hàng cấm) */
export const bannedTermBody = strictBody({ term: str('term', { min: 2, max: 60 }), code: oneOf('code', ['CONTACT', 'BANNED'] as const) });
export const bannedTermParams = idParam(64);

export const adminDecisionBody = z.unknown().transform((value) => {
  const body = object(value, ['action', 'reason', 'updatedAt']);
  const action = choice(body.action, MODERATION_ACTIONS);
  return { action, reason: text(body.reason, 'reason', action === 'APPROVE' ? 0 : 5, 300), expectedUpdatedAt: version(body.updatedAt) };
});
