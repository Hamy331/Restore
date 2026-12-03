import { z } from 'zod';
import { AppError } from '../../../common/errors/app-error.js';
import { prisma } from '../../../lib/prisma.js';

/** Công tắc admin bật/tắt được: AI soạn tin, trợ lý AI (chat và chỉ mục tìm kiếm của nó), AI duyệt tin */
export type AiSwitch = 'compose' | 'assistant' | 'review';

export const pricesSchema = z.record(z.string(), z.object({ input: z.number().nonnegative(), output: z.number().nonnegative() }));
/** USD cho 1 triệu token theo model */
export type AiPrices = z.infer<typeof pricesSchema>;

export type AiSettings = {
  composeEnabled: boolean; assistantEnabled: boolean; reviewEnabled: boolean;
  usdToVnd: number; prices: AiPrices;
};

/** Cấu hình khi admin chưa lưu lần nào */
export const AI_DEFAULTS: AiSettings = { composeEnabled: true, assistantEnabled: true, reviewEnabled: true, usdToVnd: 25000, prices: {} };

/** Đọc lại sau ngần này: admin tắt một tính năng thì tối đa 30 giây sau mọi máy chủ mới tắt theo */
const CACHE_MS = 30_000;
let cached: { value: AiSettings; at: number } | undefined;

/** Cấu hình AI (chưa có dòng nào thì dùng mặc định: bật hết, chưa có bảng giá) */
export async function aiSettings(now = Date.now()): Promise<AiSettings> {
  if (cached && now - cached.at < CACHE_MS) return cached.value;
  try {
    const row = await prisma.aiConfig.findUnique({ where: { id: 'default' } });
    const prices = pricesSchema.safeParse(row?.prices ?? {});
    const value: AiSettings = row
      ? { composeEnabled: row.composeEnabled, assistantEnabled: row.assistantEnabled, reviewEnabled: row.reviewEnabled,
        usdToVnd: row.usdToVnd, prices: prices.success ? prices.data : {} }
      : AI_DEFAULTS;
    cached = { value, at: now };
    return value;
  } catch {
    // Không đọc được DB: giữ cấu hình đã biết gần nhất, chưa có thì mặc định
    return cached?.value ?? AI_DEFAULTS;
  }
}

/** Gọi sau khi admin sửa cấu hình để máy chủ này áp dụng ngay */
export function clearAiSettingsCache() {
  cached = undefined;
}

/** AI_ENABLED và GEMINI_API_KEY trong .env: công tắc tổng */
export const aiProviderConfigured = () => process.env.AI_ENABLED === 'true' && Boolean(process.env.GEMINI_API_KEY?.trim());

const FIELD = { compose: 'composeEnabled', assistant: 'assistantEnabled', review: 'reviewEnabled' } as const;

/** Tính năng đang bật (công tắc tổng và công tắc của admin) */
export async function aiFeatureEnabled(name: AiSwitch): Promise<boolean> {
  return aiProviderConfigured() && (await aiSettings())[FIELD[name]];
}

const DISABLED_MESSAGE: Record<AiSwitch, string> = {
  compose: 'Tính năng AI soạn tin đang tạm tắt.',
  assistant: 'Trợ lý AI đang tạm tắt.',
  review: 'AI duyệt tin đang tạm tắt.',
};

/** Ném 503 AI_DISABLED khi admin đã tắt tính năng (chưa cấu hình AI thì để configuredProvider báo AI_NOT_CONFIGURED) */
export async function assertAiFeature(name: AiSwitch) {
  if (!(await aiSettings())[FIELD[name]]) throw new AppError(503, 'AI_DISABLED', DISABLED_MESSAGE[name]);
}

/** Tính năng AI app được hiện (nút "Soạn bằng AI", bong bóng trợ lý) */
export async function publicAiFeatures() {
  const [compose, assistant] = await Promise.all([aiFeatureEnabled('compose'), aiFeatureEnabled('assistant')]);
  return { compose, assistant };
}
