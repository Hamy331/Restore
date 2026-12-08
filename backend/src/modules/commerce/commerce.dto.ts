import type { z } from 'zod';
import type {
  adminOrderQuery, professionalBody, professionalQuery, promotionPackageBody, quoteQuery, storeOrderBody, storePackageBody,
  renewalBody, subscribeBody,
} from './commerce.validator.js';

/* Vào (suy ra từ schema). Kết quả trả ra là bản ghi Prisma kèm quan hệ, giữ nguyên như API cũ. */

export type StoreOrderInput = z.output<typeof storeOrderBody>;
export type SubscribeInput = z.output<typeof subscribeBody>;
export type RenewalInput = z.output<typeof renewalBody>;
export type QuoteQuery = z.output<typeof quoteQuery>;
export type ProfessionalInput = z.output<typeof professionalBody>;
export type ProfessionalQuery = z.output<typeof professionalQuery>;
export type PromotionPackageInput = z.output<typeof promotionPackageBody>;
export type IdParams = { id: string };
export type AdminOrderQuery = z.output<typeof adminOrderQuery>;
export type StorePackageInput = z.output<typeof storePackageBody>;

