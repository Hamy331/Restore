import { HomeBanner } from '@prisma/client';
import type { z } from 'zod';
import type { bannerBody } from './home.validator.js';

/* ---------- Vào (suy ra từ schema) ---------- */

export type BannerInput = z.output<ReturnType<typeof bannerBody>>;
export type BannerIdParams = { id: string };

/* ---------- Ra ---------- */

/** Banner cho app: đúng với HomeBanner.fromJson ở Flutter */
export type HomeBannerDto = { id: string; imageUrl: string | null; route: string | null };

export const toHomeBannerDto = (banner: HomeBanner): HomeBannerDto => ({
  id: banner.id,
  imageUrl: banner.imageUrl,
  route: banner.route,
});
