import bcrypt from 'bcrypt';
import { Prisma, PrismaClient } from '@prisma/client';
import { findWard } from '../src/modules/catalog/services/catalog.service.js';
import { listingLocation } from '../src/modules/catalog/catalog.validator.js';
import { PROFESSIONAL_TERMS_VERSION } from '../src/modules/commerce/professional.js';
import { PARTNER_TERMS_VERSION } from '../src/modules/partners/partner.validator.js';
import { DEMO_PASSWORD } from './seed/demo.js';
import { listingImages } from './seed/listing-photos.js';
import { seedUuid } from './seed/seed-id.js';
import { mapLegacyListing } from './seed/legacy-categories.js';
import { PARTNERS, PRO_SELLERS, type SeedListing } from './seed/partners.js';

/**
 * Đối tác RoundStore và người bán Professional để test mục Đối Tác RoundStore:
 * 20 Đối tác (Professional còn hạn, hồ sơ đã duyệt kèm chính sách bảo hành / đổi trả, ảnh bìa, 3-4 tin, vài poster)
 * và 5 người bán Professional (gói BASIC, 1-2 tin). Mật khẩu chung Password@123.
 *
 *   npm run db:seed:partners                 # thêm / cập nhật
 *   npm run db:seed:partners -- --remove     # xóa toàn bộ
 *
 * Chạy lại bao nhiêu lần cũng được: giữ nguyên id, ngày đăng, hạn gói và hạn tin tính lại theo hôm nay.
 * Cần chạy `npm run db:seed` trước (danh mục, gói cửa hàng, cấu hình Professional).
 */
const prisma = new PrismaClient();
const remove = process.argv.slice(2).includes('--remove');

const DAY = 24 * 60 * 60 * 1000;
// Id trong DB là UUID sinh cố định từ tên seed (seedUuid); giữ tiền tố "shop-" của dữ liệu cũ để id không đổi
const partnerUserId = (key: string) => seedUuid(`shop-${key}`);
const proUserId = (key: string) => seedUuid(`pro-seller-${key}`);
/** [ownerName] là tên seed của chủ tin (VD shop-samsung), không phải UUID */
const listingIdOf = (ownerName: string, index: number) => seedUuid(`${ownerName}-listing-${index + 1}`);
const userIds = [...PARTNERS.map((partner) => partnerUserId(partner.key)), ...PRO_SELLERS.map((seller) => proUserId(seller.key))];
/** Poster seed: 14 ngày; mỗi lượt chỉ [homeSlots] poster chạy cùng lúc, số còn lại xếp lịch ngay sau */
const POSTER_DAYS = 14;

/** "Phường, Tỉnh" của mã phường */
function areaOf(ward: string) {
  return listingLocation({ provinceCode: findWard(ward)?.parentCode, wardCode: ward, streetAddress: '' });
}

/** Mã số thuế giả lập 10 số, cố định theo thứ tự */
const taxCodeOf = (index: number) => `03${String(1000_0000 + index * 137).slice(-8)}`;

async function removeAll() {
  // Hồ sơ Đối tác, poster, gói, ListingFavorite xóa theo cascade của User / Listing
  const listings = await prisma.listing.deleteMany({ where: { ownerId: { in: userIds } } });
  const users = await prisma.user.deleteMany({ where: { id: { in: userIds } } });
  console.log('Đã xóa Đối tác và người bán Professional:', { users: users.count, listings: listings.count });
}

async function upsertListings(ownerName: string, ward: string, listings: SeedListing[], now: number,
  displayDays: (categoryId: string) => number) {
  const ownerId = seedUuid(ownerName);
  const location = areaOf(ward);
  for (const [index, item] of listings.entries()) {
    const id = listingIdOf(ownerName, index);
    const publishedAt = new Date(now - item.daysAgo * DAY - index * 11 * 60 * 1000);
    const mapped = mapLegacyListing(item);
    const data = {
      ownerId, categoryId: mapped.categoryId, subcategoryId: mapped.subcategoryId, title: item.title, description: item.description,
      price: new Prisma.Decimal(item.price),
      isNegotiable: false, condition: item.condition, status: 'AVAILABLE' as const, reviewReason: null,
      allowSale: true, allowExchange: item.allowExchange ?? false, exchangeWish: item.exchangeWish ?? '',
      sellerType: 'BUSINESS' as const, attributes: mapped.attributes as Prisma.InputJsonObject, location: location as Prisma.InputJsonObject,
      images: listingImages(item.title),
      createdAt: publishedAt, publishedAt,
      expiresAt: new Date(publishedAt.getTime() + displayDays(mapped.categoryId) * DAY),
      startsAt: null, displayDays: null, paidDays: 0, paidCredits: 0,
    };
    await prisma.listing.upsert({ where: { id }, create: { id, ...data }, update: data });
  }
}

async function seedAll() {
  const categories = await prisma.category.findMany({ select: { id: true, displayDays: true, maxDisplayDays: true } });
  const packages = new Map((await prisma.storePackage.findMany()).map((item) => [item.id, item]));
  const config = await prisma.professionalConfig.findUnique({ where: { id: 'default' } });
  const pro = packages.get('pro');
  const basic = packages.get('basic');
  if (!categories.length || !pro || !basic || !config) {
    throw new Error('Chưa có danh mục / gói cửa hàng / cấu hình Professional. Chạy `npm run db:seed` trước.');
  }
  const rules = new Map(categories.map((category) => [category.id, category]));
  for (const item of [...PARTNERS.flatMap((partner) => partner.listings), ...PRO_SELLERS.flatMap((seller) => seller.listings)]) {
    if (!rules.has(mapLegacyListing(item).categoryId)) throw new Error(`Không có danh mục ${item.categoryId}`);
  }
  // Số ngày hiển thị miễn phí theo gói, không quá tối đa của danh mục
  const daysFor = (percent: number) => (categoryId: string) => {
    const rule = rules.get(categoryId)!;
    return Math.min(rule.maxDisplayDays, Math.round(rule.displayDays * percent / 100));
  };

  const password = await bcrypt.hash(DEMO_PASSWORD, 12);
  const now = Date.now();
  const subscription = (userId: string, packageId: string) => {
    const data = { packageId, startsAt: new Date(now - 5 * DAY), endsAt: new Date(now + 25 * DAY) };
    return prisma.storeSubscription.upsert({ where: { userId }, create: { userId, ...data }, update: data });
  };
  const professional = (userId: string, paidDays: number) => {
    const data = { paidUntil: new Date(now + paidDays * DAY), termsVersion: PROFESSIONAL_TERMS_VERSION, termsAcceptedAt: new Date(now - 30 * DAY) };
    return prisma.professionalSubscription.upsert({ where: { userId }, create: { userId, ...data }, update: data });
  };

  const homeSlots = Math.min(config.posterHomeSlots, 5);
  let posterIndex = 0;
  for (const [index, partner] of PARTNERS.entries()) {
    const id = partnerUserId(partner.key);
    const user = {
      email: `${partner.key}@partner.restore.vn`, fullName: partner.name, username: partner.username, phone: partner.phone,
      phoneVerifiedAt: new Date(now - (partner.approvedDaysAgo + 7) * DAY),
      avatarUrl: `assets/images/shops/${partner.key}.png`, bio: partner.description,
      coverUrl: `https://picsum.photos/seed/restore-shop-${partner.key}/1200/600`,
      password, status: 'ACTIVE' as const, role: 'USER' as const,
    };
    await prisma.user.upsert({ where: { id }, create: { id, ...user }, update: user });
    await subscription(id, pro.id);
    await professional(id, 90);
    const approvedAt = new Date(now - partner.approvedDaysAgo * DAY);
    const application = {
      status: 'APPROVED' as const, businessName: partner.name, taxCode: taxCodeOf(index), documentUrls: [],
      warrantyMonths: partner.warrantyMonths, returnDays: partner.returnDays, termsVersion: PARTNER_TERMS_VERSION,
      submittedAt: new Date(approvedAt.getTime() - 2 * DAY), reviewedAt: approvedAt, approvedAt, rejectNote: null,
    };
    await prisma.partnerApplication.upsert({ where: { userId: id }, create: { userId: id, ...application }, update: application });
    await upsertListings(`shop-${partner.key}`, partner.ward, partner.listings, now, daysFor(pro.freeDaysPercent));

    const posterId = seedUuid(`shop-${partner.key}-banner`);
    if (partner.poster && homeSlots > 0) {
      // [homeSlots] poster đầu chạy từ 2 ngày trước; các poster sau xếp lịch nối tiếp (chờ tới lượt)
      const round = Math.floor(posterIndex / homeSlots);
      posterIndex += 1;
      const startsAt = new Date(now - 2 * DAY + round * POSTER_DAYS * DAY);
      const poster = {
        userId: id, title: partner.poster.title, imageUrl: partner.poster.image, status: 'APPROVED' as const,
        startsAt, endsAt: new Date(startsAt.getTime() + POSTER_DAYS * DAY), days: POSTER_DAYS, priceCredits: 0,
        listingId: listingIdOf(`shop-${partner.key}`, 0), reviewedAt: new Date(now - 3 * DAY),
      };
      await prisma.partnerPoster.upsert({ where: { id: posterId }, create: { id: posterId, ...poster }, update: poster });
    } else {
      await prisma.partnerPoster.deleteMany({ where: { id: posterId } });
    }
  }

  for (const seller of PRO_SELLERS) {
    const id = proUserId(seller.key);
    const user = {
      email: `${seller.key}@pro.restore.vn`, fullName: seller.fullName, username: seller.username, phone: seller.phone,
      password, status: 'ACTIVE' as const, role: 'USER' as const,
    };
    await prisma.user.upsert({ where: { id }, create: { id, ...user }, update: user });
    await subscription(id, basic.id);
    await professional(id, 60);
    await upsertListings(`pro-seller-${seller.key}`, seller.ward, seller.listings, now, daysFor(basic.freeDaysPercent));
  }

  // Người theo dõi: các người bán Professional rồi các Đối tác khác, theo số followers của từng Đối tác
  const followers = [...PRO_SELLERS.map((seller) => proUserId(seller.key)), ...PARTNERS.map((partner) => partnerUserId(partner.key))];
  await prisma.userFollow.deleteMany({
    where: { followingId: { in: PARTNERS.map((partner) => partnerUserId(partner.key)) }, followerId: { in: followers } },
  });
  const follows = PARTNERS.flatMap((partner) => followers
    .filter((userId) => userId !== partnerUserId(partner.key))
    .slice(0, partner.followers)
    .map((followerId) => ({ followerId, followingId: partnerUserId(partner.key) })));
  await prisma.userFollow.createMany({ data: follows, skipDuplicates: true });

  console.log('Seed Đối tác xong:', {
    partners: PARTNERS.length, partnerListings: PARTNERS.reduce((sum, partner) => sum + partner.listings.length, 0),
    posters: posterIndex, proSellers: PRO_SELLERS.length,
    proListings: PRO_SELLERS.reduce((sum, seller) => sum + seller.listings.length, 0), follows: follows.length,
  });
  console.log(`Đăng nhập Đối tác: ${PARTNERS[0].key}@partner.restore.vn / ${DEMO_PASSWORD}`);
  console.log(`Đăng nhập Professional: ${PRO_SELLERS[0].key}@pro.restore.vn / ${DEMO_PASSWORD}`);
}

(remove ? removeAll() : seedAll())
  .catch((error) => { console.error(error); process.exitCode = 1; })
  .finally(() => prisma.$disconnect());
