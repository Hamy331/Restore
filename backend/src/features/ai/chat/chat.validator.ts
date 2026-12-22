import { z } from 'zod';
import { CONDITION_FILTERS } from '../rag/services/listings/listing-condition.service.js';
export const conversationId = z.string().uuid();
export const messageBody = z.object({
  requestId: z.string().uuid(),
  message: z.string().trim().min(1).max(2000),
}).strict();

// Kiểm tra đối số công cụ trước khi chạy tìm kiếm, đọc chi tiết hoặc tra cứu tài liệu.
export const searchArgs = z.object({
  q: z.string().max(100),
  minPrice: z.string().regex(/^\d{1,12}$/).optional(),
  maxPrice: z.string().regex(/^\d{1,12}$/).optional(),
  categoryId: z.string().max(100).optional(),
  subcategoryId: z.string().max(100).optional(),
  brand: z.string().trim().min(1).max(80).optional(),
  /** Khu vực người dùng nói (VD "TP.HCM", "Cầu Giấy, Hà Nội"): nhận ra tỉnh/thành thì chỉ lấy tin ở đó */
  area: z.string().trim().min(1).max(100).optional(),
  /** Tình trạng người dùng yêu cầu: chỉ lấy tin đúng mức đó, USED là mọi mức trừ Mới tinh */
  condition: z.enum(CONDITION_FILTERS).optional(),
  /** Nhu cầu thêm (VD "cho sinh viên", "pin trâu"): chỉ để xếp hạng theo nghĩa, không dùng để so khớp chữ */
  context: z.string().max(200).optional(),
}).strict().refine((value) => !value.minPrice || !value.maxPrice || Number(value.minPrice) <= Number(value.maxPrice), { message: 'Giá thấp nhất phải không lớn hơn giá cao nhất.' });
export const detailsArgs = z.object({ ids: z.array(z.string().min(1).max(100)).min(1).max(3) }).strict();
export const knowledgeArgs = z.object({ query: z.string().trim().min(2).max(300) }).strict();
export const noArgs = z.object({}).strict();
