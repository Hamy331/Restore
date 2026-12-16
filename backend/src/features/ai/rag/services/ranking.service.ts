import { lexicalVector } from './lexical.service.js';

// Một số mã lỗi hoặc cụm từ chính xác chỉ khớp từ khóa. Giữ lại khi phần lớn từ có nghĩa đều xuất hiện.
export function keywordMatch(query: string) {
  const terms = lexicalVector(query).indices;
  return (text: string) => {
    if (!terms.length) return false;
    const words = new Set(lexicalVector(text).indices);
    const matches = terms.filter(term => words.has(term)).length;
    return matches >= Math.ceil(terms.length * 0.6);
  };
}

/** Điểm RRF dùng để sắp xếp sau khi đã kiểm tra độ liên quan. */
export function rankChunks<T extends { id: string; score: number }>(chunks: T[]): T[] {
  const unique = new Map(chunks.map((chunk) => [chunk.id, chunk]));
  return [...unique.values()].sort((a, b) => b.score - a.score || a.id.localeCompare(b.id)).slice(0, 5);
}
