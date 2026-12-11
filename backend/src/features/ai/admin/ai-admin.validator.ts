import { z } from 'zod';
import { AppError } from '../../../common/errors/app-error.js';
import { boolean, integer, object, page } from '../../../common/validation/admin-input.js';

/** Khoảng thời gian trên trang AI: 1, 7 hoặc 30 ngày gần nhất */
export const AI_RANGES = { '1d': 1, '7d': 7, '30d': 30 } as const;
export type AiRange = keyof typeof AI_RANGES;

/** Số model tối đa trong bảng giá */
export const MAX_PRICED_MODELS = 30;
/** Giá USD cho 1 triệu token, chặn trên để nhập nhầm không làm hỏng số liệu */
const MAX_PRICE = 1000;

function range(value: unknown): AiRange {
  if (value == null) return '7d';
  if (typeof value !== 'string' || !(value in AI_RANGES)) throw new AppError(400, 'INVALID_QUERY', 'Khoảng thời gian không hợp lệ.');
  return value as AiRange;
}

/** Query GET /admin/ai/summary: range=1d|7d|30d (mặc định 7d) */
export const aiSummaryQuery = z.object({ range: z.unknown().optional().transform(range) });

/** Query GET /admin/ai/review-overrides: range, page */
export const aiOverridesQuery = z.object({ range: z.unknown().optional().transform(range), page: z.unknown().optional().transform(page) });

function price(value: unknown) {
  if (typeof value !== 'number' || !Number.isFinite(value) || value < 0 || value > MAX_PRICE) {
    throw new AppError(400, 'INVALID_ADMIN_INPUT', `Giá phải từ 0 đến ${MAX_PRICE} USD cho 1 triệu token.`);
  }
  return Math.round(value * 10_000) / 10_000;
}

function prices(value: unknown) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Bảng giá không hợp lệ.');
  const entries = Object.entries(value);
  if (entries.length > MAX_PRICED_MODELS) throw new AppError(400, 'INVALID_ADMIN_INPUT', `Tối đa ${MAX_PRICED_MODELS} model.`);
  return Object.fromEntries(entries.map(([model, item]) => {
    if (!/^[\w.:/-]{1,100}$/.test(model)) throw new AppError(400, 'INVALID_ADMIN_INPUT', 'Tên model không hợp lệ.');
    const row = object(item, ['input', 'output']);
    return [model, { input: price(row.input), output: price(row.output) }];
  }));
}

/**
 * Body PUT /admin/ai/config: { composeEnabled, assistantEnabled, reviewEnabled, usdToVnd, prices { "<model>": { input, output } } }
 * (giá USD cho 1 triệu token; token suy nghĩ tính theo giá output)
 */
export const aiConfigBody = z.unknown().transform((value) => {
  const body = object(value, ['composeEnabled', 'assistantEnabled', 'reviewEnabled', 'usdToVnd', 'prices']);
  return {
    composeEnabled: boolean(body.composeEnabled),
    assistantEnabled: boolean(body.assistantEnabled),
    reviewEnabled: boolean(body.reviewEnabled),
    usdToVnd: integer(body.usdToVnd, 1000, 100_000),
    prices: prices(body.prices),
  };
});

export type AiSummaryQuery = z.output<typeof aiSummaryQuery>;
export type AiOverridesQuery = z.output<typeof aiOverridesQuery>;
export type AiConfigInput = z.output<typeof aiConfigBody>;
