import { AppError } from '../../../common/errors/app-error.js';
import { findProvince, locatePoint, type Unit } from '../../catalog/index.js';
import { AreaDto, BannerInput, toHomeBannerDto } from '../home.dto.js';
import { listRunningPosters } from '../../partners/index.js';
import * as homeRepository from '../repositories/home.repository.js';
import { NATIONWIDE_AREA } from '../home.type.js';

/** Bản chụp JSON của banner để lưu vào AdminAudit */
const snapshot = (value: unknown) => JSON.parse(JSON.stringify(value));

/** Khu vực từ tỉnh: tên đầy đủ và tên ngắn ("Hồ Chí Minh") để app hiển thị gọn */
const toArea = (province: Unit): AreaDto => ({ code: province.code, name: province.name, shortName: province.shortName ?? province.name });

/**
 * Khu vực đang xem ở trang chủ.
 * Ưu tiên provinceCode, sau đó tới tọa độ GPS; không có gì thì trả "Toàn quốc".
 */
export function resolveArea(input: { provinceCode?: string; point?: { latitude: number; longitude: number } }): AreaDto {
  if (input.provinceCode) {
    const province = findProvince(input.provinceCode);
    if (!province) throw new AppError(404, 'AREA_NOT_FOUND', 'Không tìm thấy tỉnh/thành này.', 'provinceCode');
    return toArea(province);
  }
  if (input.point) {
    const province = locatePoint(input.point)?.province;
    if (province) return toArea(province);
  }
  return NATIONWIDE_AREA;
}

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
