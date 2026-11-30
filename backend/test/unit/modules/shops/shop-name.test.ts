import assert from 'node:assert/strict';
import test, { type TestContext } from 'node:test';
import { prisma } from '../../../../src/lib/prisma.js';
import { toListingDto, type ListingRecord } from '../../../../src/modules/listings/listing.dto.js';
import { serialize } from '../../../../src/modules/feeds/feed.dto.js';
import { findStorefront } from '../../../../src/modules/users/repositories/profile.repository.js';
import { findShopOfOwner } from '../../../../src/modules/notifications/repositories/notification.repository.js';
import { findShopIds } from '../../../../src/modules/search/repositories/search.repository.js';
import { toShopDto } from '../../../../src/modules/shops/shop.dto.js';
import { shopSelect, type ShopRecord } from '../../../../src/modules/shops/repositories/shop.repository.js';
import { createMyShop, getMyShop, sellerAccess, updateMyShop } from '../../../../src/modules/shops/services/my-shop.service.js';
import { SHOP_TERMS_VERSION, shopCreateBody, shopUpdateBody } from '../../../../src/modules/shops/my-shop.validator.js';

const now = new Date('2026-11-29T07:00:00Z');

/** Prisma tạo phương thức qua Proxy, nên thay và trả lại trực tiếp thay vì mock descriptor. */
function mockMethod(t: TestContext, target: object, key: string, implementation: unknown) {
  const original = Reflect.get(target, key);
  Reflect.set(target, key, implementation);
  t.after(() => { Reflect.set(target, key, original); });
}

const record = (name = '', status: 'PENDING' | 'APPROVED' | 'REJECTED' = 'PENDING') => ({
  id: 'shop', ownerId: 'owner', name, tagline: '', description: '', logoUrl: null, coverUrl: null,
  accentColor: null, verificationType: null, verifiedAt: null, certificateCode: null,
  categoryIds: ['electronics'], address: null, openingHours: null, contactPhone: null,
  businessEmail: null, website: null, createdAt: now, status,
  rejectNote: null, reviewedAt: null, verification: null,
  owner: { fullName: 'Lan Nguyễn', ratingAverage: 0, ratingCount: 0, status: 'ACTIVE',
    username: 'lan', _count: { followers: 4 } },
});

function mockReads(t: TestContext, current: () => ReturnType<typeof record> | null,
  professional: { trialStartsAt: Date; trialEndsAt: Date; paidUntil: Date | null } | null = null) {
  mockMethod(t, prisma.shop, 'findUnique', async () => current());
  mockMethod(t, prisma.professionalSubscription, 'findUnique', async () => professional);
  mockMethod(t, prisma.listing, 'count', async () => 2);
  mockMethod(t, prisma.shopBanner, 'count', async () => 0);
}

test('shop DTO dùng tên hiển thị và giữ tên tự đặt riêng cho form sửa', () => {
  assert.equal(shopSelect.owner.select.fullName, true);
  const fallback = toShopDto(record() as ShopRecord, { listingCount: 2, isFollowing: false });
  assert.equal(fallback.name, 'Lan Nguyễn');
  assert.equal(fallback.nameOverride, '');
  assert.equal(fallback.followerCount, 4);
  const custom = toShopDto(record('Đồ cũ nhà Lan') as ShopRecord, { listingCount: 2, isFollowing: true });
  assert.equal(custom.name, 'Đồ cũ nhà Lan');
  assert.equal(custom.nameOverride, 'Đồ cũ nhà Lan');
});

test('đăng ký không gửi tên lưu chuỗi rỗng, miễn phí và trả tên hiển thị', async (t) => {
  let saved: ReturnType<typeof record> | null = null;
  let created: Record<string, unknown> | undefined;
  const tx = {
    shop: {
      findUnique: async () => null,
      create: async ({ data }: { data: Record<string, unknown> }) => {
        created = data;
        saved = { ...record(), ...data };
        return saved;
      },
    },
    category: { findFirst: async () => ({ id: 'electronics' }) },
  };
  mockMethod(t, prisma, '$transaction', async (work: (client: typeof tx) => Promise<unknown>) => work(tx));
  mockReads(t, () => saved);
  const result = await createMyShop('owner', shopCreateBody.parse({
    categoryId: 'electronics', termsVersion: SHOP_TERMS_VERSION,
  }), now);
  assert.equal(created?.name, '');
  assert.equal(created?.registrationCredits, 0);
  assert.equal(created?.termsVersion, SHOP_TERMS_VERSION);
  assert.equal(result.shop?.name, 'Lan Nguyễn');
  assert.equal(result.shop?.nameOverride, '');
  assert.equal(result.registration.fee, 0);
});

test('xoá tên của shop chưa duyệt về tên chủ shop, bỏ trường name thì giữ nguyên', async (t) => {
  let shop = record('Đồ cũ nhà Lan');
  const updates: Record<string, unknown>[] = [];
  mockReads(t, () => shop);
  mockMethod(t, prisma.shop, 'update', async ({ data }: { data: Record<string, unknown> }) => {
    updates.push(data);
    shop = { ...shop, ...Object.fromEntries(Object.entries(data).filter(([, value]) => value !== undefined)) };
    return shop;
  });
  const result = await updateMyShop('owner', shopUpdateBody.parse({ name: '   ' }), now);
  assert.equal(updates[0]?.name, '');
  assert.equal(result.shop?.name, 'Lan Nguyễn');
  assert.equal(result.shop?.nameOverride, '');
  await updateMyShop('owner', shopUpdateBody.parse({ tagline: 'Đồ dùng đã qua sử dụng' }), now);
  assert.equal(updates[1]?.name, undefined);
});

test('shop đã duyệt lưu tên không đổi được, đổi hoặc xoá tên vẫn bị khoá', async (t) => {
  let shop = record('', 'APPROVED');
  let writes = 0;
  mockReads(t, () => shop);
  mockMethod(t, prisma.shop, 'update', async () => { writes++; return shop; });
  await updateMyShop('owner', shopUpdateBody.parse({ name: '', tagline: 'Mô tả mới' }), now);
  await updateMyShop('owner', shopUpdateBody.parse({ tagline: 'Mô tả khác' }), now);
  assert.equal(writes, 2);
  await assert.rejects(updateMyShop('owner', shopUpdateBody.parse({ name: 'Tên mới' }), now),
    { code: 'SHOP_NAME_LOCKED' });
  shop = record('Đồ cũ nhà Lan', 'APPROVED');
  await updateMyShop('owner', shopUpdateBody.parse({ name: 'Đồ cũ nhà Lan' }), now);
  await assert.rejects(updateMyShop('owner', shopUpdateBody.parse({ name: '' }), now),
    { code: 'SHOP_NAME_LOCKED' });
  assert.equal(writes, 3);
});

test('tên tự đặt vẫn bị chặn nội dung không hợp lệ trước khi ghi', async (t) => {
  mockReads(t, () => record());
  mockMethod(t, prisma.shop, 'update', async () => { throw new Error('Không được ghi'); });
  await assert.rejects(updateMyShop('owner', shopUpdateBody.parse({ name: 'Shop số 1' }), now),
    { code: 'SHOP_NAME_NOT_ALLOWED' });
});

test('tóm tắt Professional phân biệt hạn dùng thử và hạn trả trước', async (t) => {
  const shop = record('', 'APPROVED');
  const trialEndsAt = new Date('2026-12-05T07:00:00Z');
  const paidUntil = new Date('2027-03-05T07:00:00Z');
  mockReads(t, () => shop, { trialStartsAt: now, trialEndsAt, paidUntil });
  mockMethod(t, prisma.user, 'findUnique', async () => ({ role: 'USER', shop }));
  const access = await sellerAccess('owner', now);
  const overview = await getMyShop('owner', now);
  assert.deepEqual(overview.professional, access.professional);
  assert.deepEqual(access.professional, { status: 'TRIAL', active: true,
    endsAt: paidUntil, trialEndsAt, paidUntil });
  assert.equal(access.canPost, true);
});

test('tin bán và tác giả Feeds không hiện tên shop rỗng', () => {
  const owner = { id: 'owner', fullName: 'Lan Nguyễn', shop: { id: 'shop', name: '',
    status: 'APPROVED', verificationType: null }, storeSubscription: null, _count: { listings: 0 } };
  const listing = toListingDto({ owner, price: '1000', location: null } as unknown as ListingRecord);
  assert.equal(listing.shopSummary?.name, 'Lan Nguyễn');
  const post = serialize({ id: 'post', authorId: 'owner', author: {
    ...owner, avatarUrl: null, role: 'USER', followers: [],
  }, likes: [], _count: { likes: 0, comments: 0 }, listing: null } as unknown as Parameters<typeof serialize>[0], 'viewer');
  assert.equal(post.author.shop?.name, 'Lan Nguyễn');
});

test('trang người bán và thông báo đọc tên chủ shop khi không đặt tên riêng', async (t) => {
  mockMethod(t, prisma.user, 'findFirst', async () => ({
    fullName: 'Lan Nguyễn', storeSubscription: null, shop: record('', 'APPROVED'),
    _count: { followers: 4 }, followers: [],
  }));
  mockMethod(t, prisma.listing, 'groupBy', async () => []);
  const storefront = await findStorefront('owner', 'viewer');
  assert.equal(storefront?.storefront.shop?.name, 'Lan Nguyễn');
  let select: unknown;
  mockMethod(t, prisma.shop, 'findFirst', async (query: { select: unknown }) => {
    select = query.select;
    return record('', 'APPROVED');
  });
  const notificationShop = await findShopOfOwner('owner');
  assert.equal(notificationShop?.name, 'Lan Nguyễn');
  assert.deepEqual(select, { id: true, name: true, logoUrl: true, owner: { select: { fullName: true } } });
});

test('tìm shop dùng tên hiển thị dự phòng cả khi khớp từ khoá và sắp xếp', async (t) => {
  const queries: string[] = [];
  mockMethod(t, prisma, '$queryRaw', async (parts: TemplateStringsArray, ...values: unknown[]) => {
    const query = parts.reduce((text, part, i) => {
      const value = values[i] as { text?: string } | undefined;
      return text + part + (value?.text ?? '');
    }, '');
    queries.push(query);
    return query.includes('SELECT COUNT(*) AS count') ? [{ count: 1n }] : [{ id: 'shop' }];
  });
  const result = await findShopIds(['lan'], 'lan', false, { limit: 10, skip: 0 });
  assert.deepEqual(result, { ids: ['shop'], totalItems: 1 });
  assert.ok(queries.every((query) => query.includes('COALESCE(NULLIF(btrim(s.name), \'\'), u."fullName")')));
});

