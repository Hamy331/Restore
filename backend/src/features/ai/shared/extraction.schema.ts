import { z } from 'zod';

const value = z.string().trim().min(1).max(100).nullable();
const price = z.string().regex(/^\d{1,12}$/).nullable();
export const slotsSchema = z.object({
  query: value.optional(), categoryId: value.optional(), subcategoryId: value.optional(), brand: value.optional(),
  minPrice: price.optional(), maxPrice: price.optional(), preferences: value.optional(),
  area: value.optional(), condition: value.optional(),
  attributes: z.record(z.string().min(1).max(60), value).refine(v => Object.keys(v).length <= 12).optional(),
}).strict();
export const extractionSchema = z.object({
  intent: z.enum(['shopping', 'knowledge', 'quota', 'insights', 'greeting', 'unclear', 'offscope']),
  slots: slotsSchema,
  newSearch: z.boolean(), searchNow: z.boolean(),
  /** Một câu gợi ý theo nhu cầu, đặt trước số tin tìm được. cleanLead() kiểm tra lại trước khi dùng */
  lead: z.string().nullable().optional(),
}).strict();
export type Extraction = z.infer<typeof extractionSchema>;
