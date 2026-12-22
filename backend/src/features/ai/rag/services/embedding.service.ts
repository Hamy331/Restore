import type { AiProvider } from '../../shared/ai.type.js';

/** Tên tài liệu đi kèm từng đoạn khi tạo vector, vì tên mục như "Quy tắc" không nói rõ đang ở chính sách nào. */
/** Sequential calls bound concurrency and respect the indexing operation deadline. */
export async function embedChunks(title: string, texts: string[], provider: AiProvider, signal: AbortSignal) {
  const rows: Array<{ text: string; embedding: number[] }> = [];
  for (const text of texts) {
    signal.throwIfAborted();
    rows.push({ text, embedding: await provider.embed(title + '\n' + text, signal) });
  }
  return rows;
}
