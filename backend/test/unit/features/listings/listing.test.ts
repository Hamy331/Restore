import assert from 'node:assert/strict';
import test from 'node:test';

test('listing search is routed as a feed query rather than a listing ID', async () => {
  const { createServer } = await import('node:http');
  const { createApp } = await import('../../../../src/app.js');
  const server = createServer(createApp());
  await new Promise<void>(resolve => server.listen(0, '127.0.0.1', resolve));
  const address = server.address() as { port: number };
  try {
    // Invalid pagination must reach feed validation without making a database query.
    const response = await fetch(`http://127.0.0.1:${address.port}/api/v1/listings/search?q=phone&limit=0`);
    assert.equal(response.status, 400);
    const body = await response.json() as { code: string };
    assert.notEqual(body.code, 'LISTING_NOT_FOUND');
  } finally {
    server.closeAllConnections();
    await new Promise<void>(resolve => server.close(() => resolve()));
  }
});
import { ListingStatus, Prisma } from '@prisma/client';
import { createInput, draftInput, feedQuery, listingFilters, orderedImages, recommendedQuery, validateAttributes } from '../../../../src/features/listings/listing.validator.js';
import { canChangeListingStatus, requireOwnedListing, updateOwnedListing } from '../../../../src/features/listings/services/listing.service.js';
import { imageExtension } from '../../../../src/features/listings/services/image.service.js';
import { AppError } from '../../../../src/common/errors/app-error.js';
import { parse } from '../../../../src/common/validation/schemas.js';
import { storeUsage } from '../../../../src/features/commerce/index.js';
import { PROVINCES, publicLocation, WARDS } from '../../../../src/features/catalog/index.js';
const province=PROVINCES[0]!;
const ward=WARDS[province.code]![0]!;
const location={provinceCode:province.code,wardCode:ward.code,streetAddress:'Nhà riêng',...ward.center,geoSource:'device'};

test('listing creation accepts supported fields and rejects invalid or silently discarded data', () => {
  const valid = {
    title: 'Bàn gỗ sồi',
    description: 'Bàn gỗ sồi còn chắc chắn, dùng tốt.',
    price: '1200000',
    condition: 'USED_GOOD',
    categoryId: 'furniture',
    isNegotiable: true,
    location,
  };
  const result=createInput(valid);
  assert.equal(result.title,valid.title);
  assert.equal(result.price,valid.price);
  assert.equal(result.allowSale,true);
  // Giá cố định: isNegotiable false được giữ
  assert.equal(result.isNegotiable, true);
  assert.equal(createInput({ ...valid, isNegotiable: false }).isNegotiable, false);
  // Tin nào cũng là tin bán: không nhận allowSale false, không còn trường trao đổi
  assert.throws(() => createInput({ ...valid, allowSale: false }), { code: 'INVALID_LISTING' });
  assert.throws(() => createInput({ ...valid, allowExchange: true }), { code: 'INVALID_LISTING' });
  assert.throws(() => createInput({ ...valid, exchangeWish: 'Đổi iPhone' }), { code: 'INVALID_LISTING' });
  // Cho tặng: giá 0, không trả giá
  const free = createInput({ ...valid, isFree: true, price: '500000' });
  assert.deepEqual([free.isFree, free.price, free.isNegotiable, free.allowSale],
    [true, '0', false, true]);
  assert.throws(() => createInput({ ...valid, price: '0' }), { code: 'INVALID_LISTING', field: 'price' });
  // Mô tả không bắt buộc; cờ mới có mặc định
  const short = createInput({ ...valid, description: '' });
  assert.deepEqual([short.description, short.multipleUnits, short.meetUp], ['', false, true]);
  assert.equal(createInput({ ...valid, multipleUnits: true, meetUp: false }).meetUp, false);
  assert.throws(() => createInput({ ...valid, meetUp: 'yes' }), { code: 'INVALID_LISTING' });
  assert.equal((result.location as {streetAddress:string}).streetAddress,'Nhà riêng');
  assert.equal((publicLocation(result.location) as unknown as {streetAddress?:string}).streetAddress,undefined);
  assert.throws(() => createInput({ ...valid, price: '1.200.000' }), { code: 'INVALID_LISTING', field: 'price' });
  assert.throws(() => createInput({ ...valid, images: ['https://example.com/a.jpg'] }), { code: 'INVALID_LISTING' });
  assert.throws(() => createInput({ ...valid, condition: 'BROKEN' }), { code: 'INVALID_LISTING', field: 'condition' });
});

test('owner lookup and update always include the authenticated owner ID', async () => {
  const calls: unknown[] = [];
  const tx = { listing: {
    findFirst: async (args: unknown) => { calls.push(args); return null; },
    updateMany: async (args: unknown) => { calls.push(args); return { count: 0 }; },
  } } as unknown as Prisma.TransactionClient;
  await assert.rejects(requireOwnedListing(tx, 'listing-1', 'user-1'), { code: 'LISTING_NOT_FOUND' });
  await assert.rejects(updateOwnedListing(tx, 'listing-1', 'user-1', ListingStatus.AVAILABLE,
    { status: ListingStatus.HIDDEN }), { code: 'LISTING_CHANGED' });
  assert.deepEqual(calls, [
    { where: { id: 'listing-1', ownerId: 'user-1', status: { not: ListingStatus.DELETED } }, include: { revision: true } },
    { where: { id: 'listing-1', ownerId: 'user-1', status: ListingStatus.AVAILABLE },
      data: { status: ListingStatus.HIDDEN } },
  ]);
});

test('sold listings cannot be reopened, and hiding follows allowed transitions', () => {
  assert.equal(canChangeListingStatus(ListingStatus.AVAILABLE, ListingStatus.HIDDEN), true);
  assert.equal(canChangeListingStatus(ListingStatus.HIDDEN, ListingStatus.AVAILABLE), true);
  assert.equal(canChangeListingStatus(ListingStatus.HIDDEN, ListingStatus.SOLD), true);
  assert.equal(canChangeListingStatus(ListingStatus.SOLD, ListingStatus.AVAILABLE), false);
  assert.equal(canChangeListingStatus(ListingStatus.AVAILABLE, ListingStatus.AVAILABLE), false);
});

test('listing images accept real supported bytes and cannot attach foreign URLs or duplicates', () => {
  assert.equal(imageExtension('image/jpeg', Buffer.from([0xff, 0xd8, 0xff, 0x00])), 'jpg');
  assert.throws(() => imageExtension('image/jpeg', Buffer.from('fake image')), { code: 'INVALID_IMAGE' });
  assert.throws(() => imageExtension('image/png', Buffer.alloc(5 * 1024 * 1024 + 1)), { code: 'INVALID_IMAGE' });
  const urls = ['/api/v1/listings/media/a.jpg', '/api/v1/listings/media/b.png'];
  assert.deepEqual(orderedImages({ images: [urls[1], urls[0]] }, urls), [urls[1], urls[0]]);
  assert.throws(() => orderedImages({ images: [urls[0], urls[0]] }, urls), { code: 'INVALID_IMAGES' });
  assert.throws(() => orderedImages({ images: [urls[0]], extra: 1 }, urls), { code: 'INVALID_IMAGES' });
  assert.throws(() => orderedImages({ images: ['https://example.com/foreign.jpg'] }, urls), { code: 'INVALID_IMAGES' });
});

test('listing filters validate range and normalize search values', () => {
  assert.deepEqual(listingFilters({ q: '  Bàn  GỖ! ', categoryId: 'furniture', condition: 'USED_GOOD', minPrice: '100000', maxPrice: '200000' }), {
    q: 'Bàn  GỖ!', words: ['ban', 'go'], exactWords: ['bàn', 'gỗ'], categoryId: 'furniture', subcategoryId: '', attributeFilters: [], sellers: [],
    conditions: ['USED_GOOD'], deals: [], minPrice: '100000', maxPrice: '200000', provinceCode: '', wardCode: '',
  });
  // Danh mục con và bộ lọc thuộc tính; danh mục con bỏ qua khi chưa chọn danh mục cha
  const sub = listingFilters({ categoryId: 'electronics', subcategoryId: 'dien-thoai', attrs: '{"brand":["Apple"]}' });
  assert.deepEqual([sub.subcategoryId, sub.attributeFilters], ['dien-thoai', [{ key: 'brand', values: ['Apple'] }]]);
  assert.equal(listingFilters({ subcategoryId: 'dien-thoai' }).subcategoryId, '');
  assert.throws(() => listingFilters({ attrs: '{bad' }), { code: 'INVALID_QUERY' });
  assert.deepEqual(listingFilters({ seller: 'personal,partner' }).sellers, ['personal', 'partner']);
  assert.throws(() => listingFilters({ seller: 'shop' }), { code: 'INVALID_QUERY' });
  // Khoảng thuộc tính số đi chung trong attrs; khu vực lọc trên server theo mã tỉnh / phường
  assert.deepEqual(listingFilters({ attrs: '{"year":{"min":2015,"max":2020}}' }).attributeFilters, [{ key: 'year', min: 2015, max: 2020 }]);
  assert.throws(() => listingFilters({ attrs: '{"year":{"min":2020,"max":2015}}' }), { code: 'INVALID_QUERY' });
  assert.equal(listingFilters({ provinceCode: '79' }).provinceCode, '79');
  assert.throws(() => listingFilters({ wardCode: "1' OR 1=1" }), { code: 'INVALID_QUERY' });
  // GET /listings chỉ đổi thứ tự khi sắp theo giá; newest giữ thứ tự feed (ưu tiên tin được đẩy)
  assert.equal(parse(feedQuery, { sort: 'price_asc' }).sort, 'price_asc');
  assert.equal(parse(feedQuery, { sort: 'newest' }).sort, undefined);
  assert.throws(() => parse(feedQuery, { sort: 'cheap' }));
  const multi = listingFilters({ condition: 'NEW, USED_GOOD,NEW', deal: 'buy' });
  assert.deepEqual(multi.conditions, ['NEW', 'USED_GOOD']);
  assert.deepEqual(multi.deals, ['buy']);
  assert.throws(() => listingFilters({ deal: 'buy,exchange' }), { code: 'INVALID_QUERY' });
  assert.deepEqual(listingFilters({ q: 'Đèn ngủ gỗ' }).words, ['den', 'ngu', 'go']);
  // Từ khoá giữ dấu đi cùng thứ tự với từ khoá bỏ dấu, để "cộ" không khớp "có"
  assert.deepEqual(listingFilters({ q: 'Xe CỘ, iPhone-15' }).exactWords, ['xe', 'cộ', 'iphone', '15']);
  assert.deepEqual(listingFilters({ q: 'Xe CỘ, iPhone-15' }).words, ['xe', 'co', 'iphone', '15']);
  assert.throws(() => listingFilters({ deal: 'rent' }), { code: 'INVALID_QUERY' });
  assert.throws(() => listingFilters({ minPrice: '200', maxPrice: '100' }), { code: 'INVALID_QUERY' });
  assert.throws(() => listingFilters({ minPrice: '-1' }), { code: 'INVALID_QUERY' });
  assert.throws(() => listingFilters({ condition: 'FAKE' }), { code: 'INVALID_QUERY' });
});

test('draft accepts missing content but publication requires complete content', () => {
  const draft = draftInput({ title: '  Bàn gỗ ', price: '', categoryId: '' });
  assert.equal(draft.title,'Bàn gỗ');
  assert.equal(draft.description,'');
  assert.equal(draft.price,'0');
  assert.equal(draft.condition,null);
  assert.equal(draft.categoryId,null);
  assert.equal(draft.location,Prisma.DbNull);
  assert.throws(() => createInput(draft), { code: 'INVALID_LISTING' });
  assert.throws(() => draftInput({ price: '-5' }), { code: 'INVALID_DRAFT' });
  assert.throws(() => draftInput({ ownerId: 'someone-else' }), { code: 'INVALID_DRAFT' });
});

test('daily listing quota counts publication time, so drafts do not consume it', async () => {
  const where: unknown[] = [];
  const tx = {
    listing: { count: async (args: { where: unknown }) => { where.push(args.where); return 0; } },
    promotion: { count: async () => 0 },
  } as unknown as Prisma.TransactionClient;
  await storeUsage(tx, 'user-1', new Date('2026-10-07T12:00:00Z'));
  assert.deepEqual(where[0], { ownerId: 'user-1', publishedAt: { gte: new Date('2026-10-07T00:00:00Z') } });
});

test('category attributes and GPS enforce supported values',()=>{
  const metadata={attributes:[{key:'year',type:'number',required:true,min:2000,max:2030},{key:'brand',type:'select',options:[{value:'apple'}]}]};
  validateAttributes({year:2026,brand:'apple'},metadata,true);
  assert.throws(()=>validateAttributes({},metadata,true),{code:'INVALID_ATTRIBUTES'});
  assert.throws(()=>validateAttributes({year:'2026'},metadata,true),{code:'INVALID_ATTRIBUTES'});
  assert.throws(()=>validateAttributes({year:1999},metadata,true),{code:'INVALID_ATTRIBUTES'});
  assert.throws(()=>validateAttributes({year:2026,brand:'fake'},metadata,true),{code:'INVALID_ATTRIBUTES'});
  assert.throws(()=>validateAttributes({ownerId:'someone'},metadata,false),{code:'INVALID_ATTRIBUTES'});
  assert.throws(()=>listingFilters({latitude:'91',longitude:'1'}),{code:'INVALID_LOCATION'});
  assert.throws(()=>listingFilters({latitude:'1'}),{code:'INVALID_QUERY'});
});

const parseFeedQuery = (query: unknown) => parse(feedQuery, query);
const parseRecommendedQuery = (query: unknown) => parse(recommendedQuery, query);

test('feed query defaults to newest page 1 with 10 items', () => {
  const query = parseFeedQuery({});
  assert.equal(query.filter, 'newest');
  assert.deepEqual(query.pagination, { page: 1, limit: 10, skip: 0 });
  assert.equal(query.filters.nearby, undefined);
});

test('feed query accepts limit and the legacy pageSize name', () => {
  assert.deepEqual(parseFeedQuery({ page: '3', limit: '10' }).pagination, { page: 3, limit: 10, skip: 20 });
  assert.equal(parseFeedQuery({ pageSize: '12' }).pagination.limit, 12);
  assert.throws(() => parseFeedQuery({ limit: '500' }), AppError);
  assert.throws(() => parseFeedQuery({ page: '0' }), AppError);
});

test('feed filters map to listing filters', () => {
  assert.throws(() => parseFeedQuery({ filter: 'nearby' }), AppError);
  const nearby = parseFeedQuery({ filter: 'nearby', latitude: '10.77', longitude: '106.7' });
  assert.deepEqual(nearby.filters.nearby, { latitude: 10.77, longitude: 106.7, radius: 5 });
  assert.throws(() => parseFeedQuery({ filter: 'exchange' }), AppError);
  assert.equal(parseFeedQuery({ filter: 'recent', ownerId: 'seller-1', page: 2 }).filters.ownerId, 'seller-1');
  assert.throws(() => parseFeedQuery({ ownerId: ['seller-1', 'seller-2'] }), AppError);
  assert.equal(parseFeedQuery({ latitude: '10.77', longitude: '106.7' }).filters.nearby, undefined);
  assert.throws(() => parseFeedQuery({ filter: 'popular' }), AppError);
});

test('recommended limit is between 1 and 20', () => {
  assert.equal(parseRecommendedQuery({}).limit, 10);
  assert.equal(parseRecommendedQuery({ limit: '5' }).limit, 5);
  assert.throws(() => parseRecommendedQuery({ limit: '21' }), AppError);
});

test('admin listings name the subcategory next to the category', async () => {
  const { toAdminListing } = await import('../../../../src/features/listings/listing.dto.js');
  const category = { id: 'electronics', name: 'Điện tử', metadata: { subcategories: [{ id: 'phones', name: { vi: 'Điện thoại', en: 'Phones' } }] } };
  assert.deepEqual(toAdminListing({ id: 'a', subcategoryId: 'phones', category }).category, { id: 'electronics', name: 'Điện tử › Điện thoại' });
  assert.deepEqual(toAdminListing({ id: 'b', subcategoryId: 'gone', category }).category, { id: 'electronics', name: 'Điện tử' });
  assert.equal(toAdminListing({ id: 'c', subcategoryId: null, category: null }).category, null);
});

test('listings show Professional / Đối tác badges and the partner policy, Đối tác only with a paid Business plan', async () => {
  const { toListingDto } = await import('../../../../src/features/listings/listing.dto.js');
  const day = 86_400_000;
  const pro = { startsAt: new Date(Date.now() - day), endsAt: new Date(Date.now() + day), package: { tier: 'PRO' } };
  const paid = { paidUntil: new Date(Date.now() + day) };
  const approved = { status: 'APPROVED', warrantyMonths: 6, returnDays: 15, approvedAt: new Date(Date.now() - 30 * day) };
  const listing = (storeSubscription: unknown, professionalSubscription: unknown, partnerApplication: unknown) => toListingDto({
    id: 'l', price: { toString: () => '1' }, allowSale: true, location: null,
    paidCredits: 0, paidDays: 0,
    owner: { id: 'u', fullName: 'A', ratingAverage: 0, ratingCount: 0, _count: { listings: 0 }, storeSubscription,
      professionalSubscription, partnerApplication },
  } as unknown as Parameters<typeof toListingDto>[0]);
  const partner = listing(pro, paid, approved);
  assert.deepEqual([partner.isProfessional, partner.isPartner, partner.partnerPolicy], [true, true, { warrantyMonths: 6, returnDays: 15 }]);
  assert.equal(listing({ ...pro, package: { tier: 'BASIC' } }, paid, approved).isPartner, true, 'gói Basic trở lên');
  assert.deepEqual([listing(null, paid, approved).isPartner, listing({ ...pro, package: { tier: 'PERSONAL' } }, paid, approved).isPartner,
    listing({ ...pro, endsAt: new Date(Date.now() - day) }, paid, approved).isPartner], [false, false, false], 'cần gói Business trả phí còn hạn');
  const professional = listing(null, paid, null);
  assert.deepEqual([professional.isProfessional, professional.isPartner, professional.partnerPolicy], [true, false, null]);
  for (const status of ['PENDING', 'REJECTED', 'EXPIRED']) {
    assert.equal(listing(pro, paid, { ...approved, status }).isPartner, false, status);
  }
  const lapsed = listing(pro, { paidUntil: new Date(Date.now() - day) }, approved);
  assert.deepEqual([lapsed.isProfessional, lapsed.isPartner, lapsed.partnerPolicy], [false, false, null], 'Professional hết hạn');
  const owner = partner.owner as Record<string, unknown>;
  assert.deepEqual([owner.professionalSubscription, owner.partnerApplication, owner.storeSubscription, 'shopId' in partner], [undefined, undefined, undefined, false],
    'không lộ bản ghi gốc trong owner');
});
