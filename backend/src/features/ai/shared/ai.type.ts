export type Part = {
  text?: string;
  thought?: boolean;
  thoughtSignature?: string;
  functionCall?: { id?: string; name: string; args: unknown };
  functionResponse?: { id?: string; name: string; response: unknown };
};
export type Content = { role: 'user' | 'model'; parts: Part[] };
export type Declaration = { name: string; description: string; parametersJsonSchema: unknown };
export interface AiProvider {
  extractNeeds?(input: unknown, signal: AbortSignal): Promise<unknown>;
  /** true: đúng cả câu. false: không dùng được. Mảng số: thứ tự (từ 1) các dòng có chữ không khớp dữ liệu. */
  verifyGrounding?(input: { question: string; answer: string; evidence: unknown }, signal: AbortSignal): Promise<boolean | number[]>;
  /** mustCallTool: bắt buộc gọi công cụ, không được trả lời bằng chữ ở lần này. */
  generate(contents: Content[], declarations: Declaration[], signal: AbortSignal, mustCallTool?: boolean): Promise<Content>;
  embed(text: string, signal: AbortSignal): Promise<number[]>;
  embeddingModel: string;
}
/**
 * Thẻ tin trong câu trả lời của trợ lý. image (ảnh bìa), condition (NEW, LIKE_NEW...), isFree, highlights (tối đa 3
 * thông số đã đổi sang nhãn, VD "128 GB") và match (exact = đúng sản phẩm hỏi, related = cùng loại) là trường mới:
 * app cũ chỉ đọc id, title, price, areaLabel; lịch sử chat cũ không có các trường này.
 */
export type ListingCard = {
  id: string; title: string; price: string; areaLabel: string;
  image?: string | null; condition?: string | null; isFree?: boolean; highlights?: string[]; match?: 'exact' | 'related';
};
/** Một đoạn tài liệu tìm được: id là mã đoạn (dùng trong [nguồn:id]), section là tên mục chứa đoạn đó. */
export type Source = { id: string; documentId: string; title: string; section?: string; text: string };
