import { redact, redactValue } from '../../../../common/security/redaction.js';
import type { AiProvider } from '../../shared/ai.type.js';
import { requiredTools } from './chat-intent.js';
import { citedIds, READ_POLICY, withoutCitations } from './citations.js';

export const NO_EVIDENCE = 'Mình chưa có đủ dữ liệu đã kiểm chứng để trả lời. Bạn thử nói rõ sản phẩm hoặc nội dung RoundStore cần tìm nhé.';

export type Evidence = { tool: string; data: unknown };
const record = (v: unknown): Record<string, any> => v && typeof v === 'object' ? v as Record<string, any> : {};
const listingTools = new Set(['search_listings', 'listing_details']);
const moneyPattern = () => /(\d[\d.,\s]*?)\s*(triệu|trieu|tr\b|nghìn|nghin|ngàn|ngan|k\b|tỷ|ty\b|đồng|dong|đ(?=\s|[.,!?;)]|$)|₫|VND)/gi;
function moneyAmount(raw: string, unit: string): string {
  unit = unit.toLowerCase();
  const multiplier = /^(triệu|trieu|tr)$/.test(unit) ? 1e6 : /^(nghìn|nghin|ngàn|ngan|k)$/.test(unit) ? 1e3 : /^(tỷ|ty)$/.test(unit) ? 1e9 : 1;
  raw = raw.replace(/\s/g, '');
  return String(multiplier === 1 ? Number(raw.replace(/[.,]/g, '')) : Number(raw.replace(',', '.')) * multiplier);
}

function hasData(e: Evidence): boolean {
  const data = record(e.data);
  if (listingTools.has(e.tool)) return Array.isArray(data.items) && data.items.length > 0;
  if (e.tool === 'search_knowledge') return Array.isArray(data.sources) && data.sources.length > 0;
  return (e.tool === 'my_quota' && Object.keys(data).length > 0) || (e.tool === 'my_seller_insights' && data.professional === true);
}

// Mỗi nhóm dữ liệu cần ít nhất một kết quả thực sự có nội dung từ đúng công cụ.
export function missingEvidence(required: string[], evidence: Evidence[]): boolean {
  return required.some(tool => !evidence.some(e => (tool === 'listings' ? listingTools.has(e.tool) : e.tool === tool) && hasData(e)));
}

/** Nếu không xác minh được câu trả lời, dựng lại từ các trường do backend cung cấp. */
export function evidenceFallback(evidence: Evidence[]): string {
  const lines: string[] = [];
  const seen = new Set<string>();
  for (const e of evidence) {
    const data = record(e.data);
    if (listingTools.has(e.tool)) for (const item of data.items ?? []) {
      if (seen.has(item.id)) continue;
      seen.add(item.id);
      lines.push(`${item.title} — ${Number(item.price).toLocaleString('vi-VN')} đ${item.areaLabel ? ` — ${item.areaLabel}` : ''}.`);
    }
    if (e.tool === 'my_quota') {
      if (data.plan?.name) lines.push(`Gói hiện tại: ${data.plan.name}.`);
      for (const [label, values] of [['Đã sử dụng', data.usage], ['Còn lại', data.remaining]] as const) {
        for (const [key, value] of Object.entries(record(values))) {
          const name = ({ drafts: 'tin nháp', today: 'tin đăng hôm nay', active: 'tin đang hiển thị', listings: 'tin đăng', boosts: 'lượt đẩy tin', listingsToday: 'tin có thể đăng hôm nay', activeListings: 'tin đang hiển thị', promotionsThisMonth: 'lượt đẩy tin trong tháng' } as Record<string, string>)[key] ?? key;
          if (typeof value === 'number' || value === null) lines.push(`${label} (${name}): ${value === null ? 'không giới hạn' : value}.`);
        }
      }
      for (const group of data.groups ?? []) lines.push(`${group.name}: đã dùng ${group.used}/${group.limit} lượt; cấp lại ${group.cycleEndsAt}.`);
      if (data.professional) lines.push(`Người bán Professional: ${data.professional.active ? 'còn hiệu lực' : 'không có hiệu lực'}.`);
    }
    if (e.tool === 'my_seller_insights' && data.professional === true) {
      lines.push(`Kỳ ${data.periodStart} – ${data.periodEnd}; kỳ trước ${data.previousStart} – ${data.previousEnd} (giờ Việt Nam).`);
      if (data.coverage?.views?.comparisonAvailable) {
        const difference = data.totals.views - data.totals.viewsPrev;
        lines.push(`Tổng lượt mở: ${data.totals.views}; kỳ trước: ${data.totals.viewsPrev}; ${difference >= 0 ? 'tăng' : 'giảm'} ${Math.abs(difference)} lượt.`);
      } else lines.push(`Lượt mở đã đo: ${data.totals.views}. Chưa đo đủ hai kỳ để so sánh.`);
      if (data.top?.[0]) lines.push(`Tin được mở nhiều nhất: ${data.top[0].title} — ${data.top[0].views} lượt (${data.top[0].location}).`);
      for (const keyword of data.keywords ?? []) lines.push(`${keyword.keyword}: ${keyword.users} người tìm${keyword.growing ? ' · đang tăng' : ''}.`);
      for (const post of data.feeds ?? []) lines.push(`Bài ${post.location}: ${post.reach} tài khoản tiếp cận trong kỳ, ${post.likes} lượt thích và ${post.comments} bình luận hiện có.`);
      for (const source of ['keywords', 'feeds']) if (!data.coverage?.[source]?.currentComplete || !data.coverage?.[source]?.comparisonAvailable) lines.push(`${source === 'keywords' ? 'Từ khoá' : 'Feeds'}: chưa đo đủ hai kỳ.`);
    }
  }
  const parts = lines.length ? [`Dữ liệu mình vừa kiểm tra được:\n${lines.join('\n')}`.slice(0, 7000)] : [];
  if (evidence.some(e => e.tool === 'search_knowledge' && hasData(e))) parts.push(READ_POLICY);
  return redact(parts.join('\n\n') || NO_EVIDENCE);
}

/** Kiểm tra tiền, số liệu, ID, đường dẫn và nguồn trước khi nhờ Gemini đối chiếu nội dung. */
export function referencesMatch(text: string, evidence: Evidence[]): boolean {
  const data = JSON.stringify(evidence);
  const prices = new Set(evidence.flatMap(e => (listingTools.has(e.tool) ? record(e.data).items ?? [] : e.tool === 'my_seller_insights' ? record(e.data).top ?? [] : []).map((i: any) => String(Number(i.price)))));
  const numbers = new Set<string>();
  function collect(value: unknown) {
    if (typeof value === 'number') numbers.add(String(value));
    else if (typeof value === 'string') {
      if (/^\d+(\.\d+)?$/.test(value)) numbers.add(String(Number(value)));
      for (const m of value.matchAll(/(?<![\p{L}\p{N}_])\d+(?:[.,]\d+)*(?![\p{L}\p{N}_])/gu)) numbers.add(m[0].replace(/[.,]/g, ''));
      for (const m of value.matchAll(moneyPattern())) prices.add(moneyAmount(m[1], m[2]));
    } else if (value && typeof value === 'object') Object.values(value).forEach(collect);
  }
  evidence.forEach(e => collect(e.data));
  const uuids = text.match(/\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b/gi) ?? [];
  if (uuids.some(id => !data.includes(id))) return false;
  for (const m of text.matchAll(/(?:mã tin|ma tin|listing id)\s*[:#]\s*([\w-]+)/gi)) {
    if (!evidence.some(e => (listingTools.has(e.tool) ? record(e.data).items ?? [] : e.tool === 'my_seller_insights' ? record(e.data).top ?? [] : []).some((i: any) => i.id === m[1]))) return false;
  }
  const sources = evidence.flatMap(e => e.tool === 'search_knowledge' ? record(e.data).sources ?? [] : []);
  if (citedIds(text).some(id => !sources.some((s: any) => s.id === id))) return false;
  const urls = text.match(/https?:\/\/[^\s)\]]+/g) ?? [];
  if (urls.some(url => !data.includes(url))) return false;
  for (const m of text.matchAll(moneyPattern())) {
    if (!prices.has(moneyAmount(m[1], m[2]))) return false;
  }
  // “4.” ở đầu dòng là số thứ tự của danh sách, không phải số liệu.
  const withoutReferences = withoutCitations(text).replace(/^[ \t]*(?:\*\*)?\d{1,2}[.)](?:\*\*)?(?=\s)/gm, '').replace(moneyPattern(), '').replace(/\b[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\b/gi, '');
  for (const m of withoutReferences.matchAll(/(?<![\p{L}\p{N}_])\d+(?:[.,]\d+)*(?![\p{L}\p{N}_])/gu)) {
    if (!numbers.has(m[0].replace(/[.,]/g, ''))) return false;
  }
  return true;
}

// chat-system.md trả dấu hiệu nội bộ. Không hiển thị phần chữ mô hình tự viết sau dấu hiệu.
export function readRedirect(text: string) {
  if (text.startsWith('[TỪ CHỐI]')) return 'offscope';
  if (text.startsWith('[HỎI LẠI]')) return 'unclear';
  return undefined;
}

/**
 * Bỏ các dòng không khớp dữ liệu, giữ phần còn lại của câu trả lời chính sách.
 * Không giữ gì nếu dòng mở đầu (thường là kết luận) sai, quá nửa số dòng sai, hoặc phần còn lại không dẫn nguồn.
 */
function keepLines(text: string, matches: (line: string, number: number) => boolean): string | undefined {
  const lines = text.split('\n').filter(line => line.trim());
  const kept = lines.filter((line, index) => matches(line, index + 1));
  const introOnly = /:\**\s*$/.test(lines[0] ?? '');
  if (kept[0] !== lines[0] && !introOnly) return undefined;
  if (kept.length * 2 < lines.length || !citedIds(kept.join('\n')).length) return undefined;
  console.warn(`[ai] answer trimmed: ${lines.length - kept.length}/${lines.length} lines`);
  return kept.join('\n');
}

/** Ghi vì sao câu trả lời bị thay, không ghi câu hỏi hay nội dung. Tra log bằng “[ai] answer replaced”. */
function rejected(reason: 'missing_data' | 'numbers_or_sources' | 'no_citation' | 'not_supported' | 'verify_failed', evidence: Evidence[]) {
  console.warn(`[ai] answer replaced: ${reason} (${[...new Set(evidence.map(e => e.tool))].join(', ')})`);
  return evidenceFallback(evidence);
}

export async function guardedAnswer(provider: AiProvider, message: string, required: string[], candidate: string, evidence: Evidence[], signal: AbortSignal): Promise<string> {
  // 1. Dữ liệu phải đến từ đúng công cụ trong lượt này. Không dùng lại số cũ trong lịch sử.
  if (missingEvidence(required, evidence)) {
    console.warn(`[ai] answer replaced: ${evidence.length ? 'nothing_found' : 'no_tool_call'} (${required.join(', ')})`);
    return NO_EVIDENCE;
  }
  let safe = redact(candidate);
  // “Giá Đẩy tin” hay “người mua” trong câu trả lời chính sách không phải là nói về tin đăng.
  const fromKnowledge = evidence.some(e => e.tool === 'search_knowledge' && hasData(e));
  // Dòng đã dẫn nguồn nói về tài liệu, nên “hạn mức” hay “thống kê” ở đó cũng không phải số liệu của tài khoản.
  const uncited = fromKnowledge ? safe.split('\n').filter(line => !citedIds(line).length).join('\n') : safe;
  const claims = requiredTools(uncited, []).filter(tool => tool !== 'listings' || !fromKnowledge);
  if (missingEvidence(claims, evidence)) return rejected('missing_data', evidence);
  if (!evidence.length) return 'Bạn muốn tìm sản phẩm hay hỏi nội dung nào về RoundStore? Bạn nói rõ thêm giúp mình nhé.';
  if (!evidence.some(hasData)) return NO_EVIDENCE;

  // 2. Kiểm tra giá, hạn mức và nguồn. Câu trả lời dựa trên tài liệu phải dẫn nguồn.
  if (!referencesMatch(safe, evidence)) {
    const kept = fromKnowledge ? keepLines(safe, line => referencesMatch(line, evidence)) : undefined;
    if (!kept || !referencesMatch(kept, evidence)) return rejected('numbers_or_sources', evidence);
    safe = kept;
  }
  const needsSources = required.includes('search_knowledge') || evidence.some(e => e.tool === 'search_knowledge');
  if (needsSources && !citedIds(safe).length) return rejected('no_citation', evidence);

  // 3. chat-verify.md đối chiếu ý nghĩa với dữ liệu thật, kể cả chính sách, hạn mức và thống kê.
  // Tối đa 10 giây trong thời gian còn lại của lượt. Nếu không xác minh được thì dùng dữ liệu gốc.
  let reason: 'not_supported' | 'verify_failed' = 'not_supported';
  try {
    const verificationSignal = AbortSignal.any([signal, AbortSignal.timeout(10_000)]);
    const verdict = await provider.verifyGrounding?.({ question: redact(message), answer: safe, evidence: redactValue(evidence) }, verificationSignal);
    if (verdict === true) return safe;
    const kept = Array.isArray(verdict) && fromKnowledge ? keepLines(safe, (_, number) => !verdict.includes(number)) : undefined;
    if (kept) return kept;
  } catch { reason = 'verify_failed'; /* Hết giờ hoặc hết hạn mức: dùng phương án dự phòng nếu lượt chưa bị hủy. */ }
  signal.throwIfAborted();
  return rejected(reason, evidence);
}
