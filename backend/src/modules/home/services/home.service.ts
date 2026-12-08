import { AppError } from '../../../common/errors/app-error.js';
import { BannerInput, toHomeBannerDto } from '../home.dto.js';
import { listRunningPosters } from '../../partners/index.js';
import * as homeRepository from '../repositories/home.repository.js';

/** Bản chụp JSON của banner để lưu vào AdminAudit */
const snapshot = (value: unknown) => JSON.parse(JSON.stringify(value));

export async function listVisibleBanners(now = new Date()) {
  const [banners, posters] = await Promise.all([homeRepository.findVisibleBanners(now), listRunningPosters(now)]);
  return [
    ...banners.map(toHomeBannerDto),
    ...posters.slice(0, 5).map(poster => ({
      id: poster.id, imageUrl: poster.imageUrl, sponsored: true,
      route: poster.listingId ? '/listings/' + poster.listingId : '/users/' + poster.partner.id,
    })),
  ];
}

/* ---------- Quản trị banner (ADMIN) ---------- */

export const listAllBanners = () => homeRepository.findAllBanners();

export function createBanner(actorId: string, { data, reason }: BannerInput) {
  return homeRepository.saveBannerWithAudit(
    (tx) => tx.homeBanner.create({ data: { ...data, title: data.title! } }),
    (banner) => ({ actorId, action: 'HOME_BANNER_CREATE', targetType: 'HOME_BANNER', targetId: banner.id, reason, after: snapshot(banner) }),
  );
}

export async function updateBanner(actorId: string, id: string, { data, reason }: BannerInput) {
  const before = await requireBanner(id);
  const startsAt = data.startsAt !== undefined ? data.startsAt : before.startsAt;
  const endsAt = data.endsAt !== undefined ? data.endsAt : before.endsAt;
  if (startsAt && endsAt && startsAt >= endsAt) {
    throw new AppError(400, 'INVALID_INPUT', 'endsAt phải sau startsAt.', 'endsAt');
  }
  return homeRepository.saveBannerWithAudit(
    (tx) => tx.homeBanner.update({ where: { id }, data }),
    (banner) => ({ actorId, action: 'HOME_BANNER_UPDATE', targetType: 'HOME_BANNER', targetId: id, reason, before: snapshot(before), after: snapshot(banner) }),
  );
}

export async function deleteBanner(actorId: string, id: string, reason = '') {
  const before = await requireBanner(id);
  await homeRepository.saveBannerWithAudit(
    (tx) => tx.homeBanner.delete({ where: { id } }),
    () => ({ actorId, action: 'HOME_BANNER_DELETE', targetType: 'HOME_BANNER', targetId: id, reason, before: snapshot(before) }),
  );
}

async function requireBanner(id: string) {
  const banner = await homeRepository.findBannerById(id);
  if (!banner) throw new AppError(404, 'BANNER_NOT_FOUND', 'Không tìm thấy banner.');
  return banner;
}
