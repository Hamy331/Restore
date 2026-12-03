import { AsyncLocalStorage } from 'node:async_hooks';

/** Tính năng gây ra lượt gọi AI, để admin biết chi phí thuộc về đâu */
export const AI_FEATURES = ['compose', 'listing_review', 'chat', 'listing_index', 'knowledge_index', 'other'] as const;
export type AiFeature = (typeof AI_FEATURES)[number];

/**
 * Ngữ cảnh của một yêu cầu dùng AI: mọi lần gọi Gemini bên trong được ghi theo tính năng và người dùng này.
 * [callId]: mã dòng AiCall cho lượt gọi Gemini đầu tiên bên trong (AI soạn tin trả mã này cho app làm composeId);
 * [recorded]: lượt ghi dòng đó, để cập nhật thêm sau khi ghi xong. Hai trường này do recordAiCall đặt.
 */
export type AiContext = { feature: AiFeature; userId?: string | null; callId?: string; recorded?: Promise<boolean> };

const storage = new AsyncLocalStorage<AiContext>();

/** Chạy [run] với ngữ cảnh AI; lời gọi Gemini lồng bên trong (kể cả await) đọc được ngữ cảnh này */
export const withAiContext = <T>(context: AiContext, run: () => T): T => storage.run(context, run);

/** Ngữ cảnh hiện tại; ngoài withAiContext (script, lời gọi lạc) thì là "other" */
export const currentAiContext = (): AiContext => storage.getStore() ?? { feature: 'other' };
