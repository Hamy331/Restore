import { lexicalVector } from '../../rag/services/lexical.service.js';
import type { CitedSource } from '../chat.type.js';
import type { Source } from '../../shared/ai.type.js';

/** [nguồn:id] hoặc [nguồn:id1, id2]. Gemini đặt dấu này sau mỗi kết luận theo chat-system.md. */
const CITATION = /\[(?:nguồn|source):([^\]]+)\]/gi;
const idsOf = (group: string) => group.split(/[,;]/).map(id => id.replace(/^\s*(?:nguồn|source):/i, '').trim()).filter(Boolean);

export const citedIds = (text: string) => [...text.matchAll(CITATION)].flatMap(match => idsOf(match[1]));
export const withoutCitations = (text: string) => text.replace(CITATION, '');

/** Dùng khi câu Gemini viết không qua được kiểm tra: đưa mục gốc cho người dùng tự đọc, không đổ nguyên văn vào chat. */
export const READ_POLICY = 'Mình chưa tóm tắt được chắc chắn câu này, nên không trả lời thay tài liệu. Bạn đọc trực tiếp các mục liên quan nhé.';

/** Dòng trong mục khớp nhất với câu đã kết luận. Chỉ để tô sáng: không đủ giống thì không tô. */
function matchingLine(sentence: string, lines: string[]): string | undefined {
  const terms = lexicalVector(sentence).indices;
  let best: string | undefined, bestScore = 0;
  for (const line of lines) {
    const words = new Set(lexicalVector(line).indices);
    const shared = terms.filter(term => words.has(term)).length;
    const score = shared / Math.min(terms.length, words.size);
    if (shared >= 3 && score >= 0.5 && score > bestScore) { best = line; bestScore = score; }
  }
  return best;
}

/**
 * Đổi mã nguồn thành số [1], [2] theo tài liệu và chỉ giữ các mục được dẫn.
 * Mỗi tài liệu là một nguồn, bên trong là các mục đã dùng cùng những dòng cần tô sáng.
 */
export function citeSources(text: string, found: Source[]): { text: string; sources: CitedSource[] } {
  const byId = new Map(found.map(source => [source.id, source]));
  const sources: CitedSource[] = [];
  const cite = (source: Source, claim: string) => {
    let index = sources.findIndex(item => item.id === source.documentId);
    if (index < 0) index = sources.push({ id: source.documentId, title: source.title, text: '', sections: [] }) - 1;
    const { sections } = sources[index];
    let section = sections.find(item => item.title === (source.section ?? '') && item.text === source.text);
    if (!section) sections.push(section = { title: source.section ?? '', text: source.text, quotes: [] });
    const lines = source.text.split('\n').filter(line => line.trim());
    for (const sentence of claim.split(/\n|(?<=[.!?])\s+/)) {
      const line = matchingLine(sentence, lines);
      if (line && !section.quotes.includes(line)) section.quotes.push(line);
    }
    return index + 1;
  };

  if (text.includes(READ_POLICY)) found.slice(0, 3).forEach(source => cite(source, ''));
  let claimStart = 0, claim = '';
  // Số đứng sau dấu câu: "… không hoàn [nguồn:a]." thành "… không hoàn. [1]"
  const numbered = text.replace(/((?:\s*\[(?:nguồn|source):[^\]]+\])+)([.,;:!?]?)/gi, (whole, group: string, mark: string, at: number) => {
    // Hai dấu nguồn liền nhau cùng nói về một câu.
    claim = text.slice(claimStart, at).trim() || claim;
    claimStart = at + whole.length;
    const numbers = citedIds(group).flatMap(id => byId.has(id) ? [cite(byId.get(id)!, claim)] : []);
    return mark + [...new Set(numbers)].map(number => ` [${number}]`).join('');
  });
  // App bản cũ chỉ đọc title và text.
  for (const source of sources) source.text = source.sections.map(({ title, text }) => title ? `${title}\n${text}` : text).join('\n\n');
  return { text: numbered.trim(), sources };
}
