import type { AssistantReply } from '../chat.type.js';
import type { AiProvider, Content } from '../../shared/ai.type.js';
import { foldVietnamese as normalize } from '../../../../common/text/vietnamese.js';
import { extractionSchema, type Extraction } from '../../shared/extraction.schema.js';
import { applyExtraction, emptyState, type ConversationState } from './chat-memory.js';
import { searchArgs } from '../chat.validator.js';
import { coreTerms } from '../../rag/services/listings/listing-source.service.js';
import { containsInstruction } from '../../shared/ai-guard.js';
import { conditionFilterOf } from '../../rag/services/listings/listing-condition.service.js';

export type CategoryOption = { id: string; name: string; attributes?: { key: string; label?: { vi: string } }[]; subcategories?: { id: string; name: string }[] };
export type Decision = { state: ConversationState; reply?: AssistantReply; search?: ReturnType<typeof searchArgs.parse>; details?: string[]; cheaper?: string; lead?: string };
function reply(state: ConversationState, text: string, suggestions?: string[]) {
  const reply: AssistantReply = { text, listings: [], sources: [], ...(suggestions ? { suggestions } : {}) };
  return { state, reply };
}
const choices = ['Tìm sản phẩm', 'Hỏi về RoundStore', 'Bắt đầu lại'];

// 1. Phản hồi ngắn dùng chung cho cả chat-extract.md và chat-system.md.
export const CLARIFY = 'Mình chưa hiểu. Bạn muốn tìm sản phẩm hay hỏi về RoundStore?';
// Từ chối khéo câu ngoài phạm vi. Dùng cả khi Gemini từ chối câu hỏi về tài khoản người khác, nên không nói “mình chưa rành” hay nhắc lại chủ đề.
export const SCOPES = [
  'Câu này mình xin phép chưa giúp được bạn rồi. Nhưng tìm đồ cũ hay giải đáp về RoundStore thì mình sẵn lòng, bạn cần gì cứ nói nhé.',
  'Tiếc quá, câu này ngoài phần mình hỗ trợ được. Bạn muốn mình tìm món gì, hay xem giúp hạn mức tài khoản của bạn không?',
  'Câu này thì mình đành chịu, mong bạn thông cảm. Nếu bạn đang tìm món đồ nào, cho mình biết tên và ngân sách, mình tìm giúp ngay.',
  'Mình là trợ lý của RoundStore nên câu này mình chưa hỗ trợ được. Bạn có muốn hỏi về cách đăng tin, trả giá hay tìm một món đồ không?',
];
export const scopeReply = () => SCOPES[Math.floor(Math.random() * SCOPES.length)];
export const PRIVATE = 'Mình không tra cứu được thông tin riêng của người khác, chỉ xem được tài khoản của bạn và các tin đăng công khai. Cần liên hệ người bán thì bạn nhắn tin ngay trong tin đăng nhé.';
// Câu xã giao soạn sẵn: trả lời ngay, không gọi Gemini.
export const HELLOS = [
  'Chào bạn! Mình có thể giúp tìm, so sánh sản phẩm và giải đáp về RoundStore. Bạn cần gì nào?',
  'Chào bạn! Hôm nay bạn muốn tìm món gì, hay cần hỏi về cách dùng RoundStore?',
  'Chào bạn, mình là trợ lý RoundStore. Bạn cho mình biết món cần tìm và ngân sách, mình tìm giúp nhé.',
  'Chào bạn! Bạn đang tìm đồ cũ hay muốn hỏi về chính sách của RoundStore?',
];
const hello = () => HELLOS[Math.floor(Math.random() * HELLOS.length)];
const HOW_ARE_YOU = 'Mình khỏe, cảm ơn bạn. Hôm nay bạn cần tìm gì trên RoundStore?';
const THANKS = 'Rất vui được giúp bạn. Bạn cần tìm sản phẩm hay hỏi thêm về RoundStore cứ nói nhé.';
const GOODBYE = 'Tạm biệt bạn, hẹn gặp lại trên RoundStore nhé.';
const NOTED = 'Bạn cần gì thêm cứ nhắn mình nhé.';

export function redirectDecision(previous: ConversationState, reason: 'unclear' | 'offscope') {
  if (reason === 'offscope') return reply({ ...previous, unclearCount: 0 }, scopeReply());
  // Giữ món đang tìm khi hỏi lại. Sau ba lần chưa rõ, cho người dùng chọn gợi ý.
  const state = structuredClone(previous);
  state.unclearCount = Math.min(3, state.unclearCount + 1);
  if (state.unclearCount >= 3) return reply(state, 'Mình chưa hiểu yêu cầu. Bạn chọn một hướng bên dưới nhé.', choices);
  const needsBudget = state.pending === 'budget';
  if (state.unclearCount === 2) {
    return reply(state, needsBudget
      ? 'Bạn có thể nhập “dưới 5 triệu” hoặc “không giới hạn ngân sách”.'
      : 'Ví dụ, “Tìm ghế gỗ dưới 1 triệu” hoặc “Cách đăng tin trên RoundStore?”.');
  }
  return reply(state, needsBudget ? 'Bạn muốn chi khoảng bao nhiêu? Bạn cũng có thể nói “tìm luôn”.' : CLARIFY);
}

// 2. Nhận diện thao tác giao diện, câu quen thuộc và câu nối tiếp trước khi gọi Gemini.
export function localDecision(previous: ConversationState, message: string): Decision | undefined {
  const q = normalize(message).trim().replace(/[.!?]+$/, '');
  if (q === 'bat dau lai') return reply(emptyState(), 'Bạn muốn tìm sản phẩm hay hỏi về RoundStore?', choices.slice(0, 2));
  if (q === 'tim san pham') { const state = emptyState(); state.intent = 'shopping'; state.pending = 'query'; return reply(state, 'Bạn muốn tìm sản phẩm gì?'); }
  if (q === 'hoi ve roundstore' || q === 'hoi ve restore') return reply({ ...previous, intent: 'knowledge', pending: null, unclearCount: 0 }, 'Bạn muốn hỏi nội dung nào về RoundStore?');
  const local = inputReply(message, true);
  if (local === CLARIFY) return redirectDecision(previous, 'unclear');
  if (local) return reply({ ...previous, unclearCount: 0 }, local);
  // “Ok” chỉ là câu khép lại khi chatbot không đang chờ trả lời. Đang hỏi ngân sách hay hỏi lại thì để bước sau hiểu tiếp.
  if (!previous.pending && !previous.unclearCount && ACKNOWLEDGE.test(plainText(message))) return reply(previous, NOTED);
  // Hiểu “cái thứ hai” theo thứ tự thẻ đã hiển thị, “rẻ hơn” theo ID đã chọn.
  const selection = resolveSelection(previous, q);
  if (selection) return selection;

  if (asksRule(q)) return { state: { ...previous, intent: 'knowledge', pending: null, unclearCount: 0 } };
  const relevant = requiredTools(message, []);
  if (relevant.includes('my_seller_insights') || (previous.intent === 'insights' && !relevant.length && /ky (?:truoc|nay)|tu khoa|luot|tang|giam|nhieu nhat/.test(q))) {
    return { state: { ...previous, intent: 'insights', pending: null, unclearCount: 0 } };
  }
  if (relevant.includes('my_quota') || relevant.includes('search_knowledge')) return { state: { ...previous, intent: relevant.includes('my_quota') ? 'quota' : 'knowledge', pending: null, unclearCount: 0 } };
  if (q === 'tiep tuc tim' && (previous.slots.query || previous.slots.categoryId)) return decide(previous, { intent: 'shopping', slots: {}, newSearch: false, searchNow: true });
  return adjustShopping(previous, q);
}

/**
 * Câu hỏi quy định có nhắc “shop của tôi”, “gói hiện tại” hay “hạn mức” phải tra chính sách, không phải số liệu tài khoản:
 * “shop của tôi bị khóa thì khiếu nại sao”, “muốn hạ gói hiện tại”, “hạn mức đăng điện thoại miễn phí là bao nhiêu”.
 */
function asksRule(q: string): boolean {
  if (/shop (?:cua )?(?:toi|minh)/.test(q) && !/thong ke|luot|tu khoa/.test(q)
    && /khieu nai|\bbi (?:khoa|go|an|phat|cam|bao cao)\b|mo khoa|vi pham|doi tac|xoa (?:shop|tai khoan)/.test(q)) return true;
  if (/\b(?:ha|nang|doi|huy|chuyen|gia han)(?: (?:cap|xuong|len|sang))? goi\b|\bgoi hien tai.{0,20}\b(?:ha|nang|doi|chuyen) (?:cap|xuong|len|sang)\b/.test(q)) return true;
  return /han muc/.test(q) && /mien phi|moi (?:thang|quy)|cap lai|goi (?:basic|growing|pro)\b/.test(q)
    && !/\b(?:toi|minh|tui|em)\b|\bcon (?:lai|bao nhieu|may)\b/.test(q);
}

// Số đứng trước danh từ là số đếm (“đăng một sản phẩm 2 lần”, “cái ba lô”), không phải thứ tự thẻ.
const COUNTED = '(?:lan|tin|bai|cai|chiec|mon|nguoi|noi|cho|ngay|tuan|thang|nam|gio|trieu|tr|nghin|ngan|tram|chuc|lo)';
const ORDINAL = new RegExp(`(?:cai|mon|san pham)(?: thu)? (dau(?: tien)?|mot|hai|ba|tu|nam|\\d+)(?![\\p{L}\\p{N}])(?! ${COUNTED}(?![\\p{L}\\p{N}]))`, 'gu');

function resolveSelection(previous: ConversationState, q: string): Decision | undefined {
  const matches = [...q.matchAll(ORDINAL)];
  if (matches.length) {
    const ordinals: Record<string, number> = { dau: 1, 'dau tien': 1, mot: 1, hai: 2, ba: 3, tu: 4, nam: 5 };
    const ids = matches.map(m => previous.results[(ordinals[m[1]] ?? Number(m[1])) - 1]);
    if (ids.some(id => !id) || ids.length > 3) return reply(previous, 'Bạn chọn sản phẩm nào trong danh sách vừa hiển thị? Mình có thể so sánh tối đa 3 sản phẩm.');
    const state = { ...previous, intent: 'shopping' as const, pending: null, selected: [...new Set(ids)], unclearCount: 0 };
    return { state, details: state.selected };
  }
  if (/^(?:re hon|co (?:cai|mon) nao re hon|tim (?:cai|mon) re hon)/.test(q)) {
    if (previous.selected.length !== 1) return reply(previous, 'Bạn muốn tìm rẻ hơn sản phẩm nào trong danh sách vừa rồi?');
    return { state: { ...previous, intent: 'shopping', unclearCount: 0, pending: null }, cheaper: previous.selected[0] };
  }
  return undefined;
}

// Người dùng bổ sung ngân sách hoặc sửa bộ lọc mà không cần nhắc lại tên món.
function adjustShopping(previous: ConversationState, q: string): Decision | undefined {
  const amount = q.match(/^(?:(?:duoi|toi da|tam|khoang|ngan sach|tang len|doi thanh)\s+)?(\d+(?:[.,]\d+)?)\s*(trieu|tr|nghin|ngan|k|dong|vnd)?$/);
  if ((previous.pending === 'budget' || previous.intent === 'shopping') && amount) {
    const factor = /^(trieu|tr)$/.test(amount[2] ?? '') ? 1e6 : /^(nghin|ngan|k)$/.test(amount[2] ?? '') ? 1e3 : 1;
    if (!amount[2] && Number(amount[1]) < 1000) return reply(previous, 'Bạn muốn nói số tiền này theo đồng, nghìn hay triệu đồng?');
    const maxPrice = String(Number(amount[1].replace(',', '.')) * factor);
    if (!/^\d{1,12}$/.test(maxPrice)) return reply(previous, 'Bạn nhập lại ngân sách bằng số tiền VND hợp lệ nhé.');
    return decide(previous, { intent: 'shopping', slots: { maxPrice }, newSearch: false, searchNow: true });
  }
  if (previous.intent === 'shopping' || previous.pending === 'budget') {
    if (/^(?:khong gioi han(?: ngan sach)?|khong co ngan sach cu the)$/.test(q)) return decide(previous, { intent: 'shopping', slots: { minPrice: null, maxPrice: null }, newSearch: false, searchNow: true });
    if (/^(?:hang nao cung duoc|bo (?:loc )?hang)$/.test(q)) return decide(previous, { intent: 'shopping', slots: { brand: null }, newSearch: false, searchNow: true });
    if (/^(?:tinh trang nao cung duoc|moi (?:hay )?cu (?:deu|gi cung) duoc|bo loc tinh trang)$/.test(q)) return decide(previous, { intent: 'shopping', slots: { condition: null }, newSearch: false, searchNow: true });
    if (/^(?:tim luon|tim giup minh truoc|khong biet|tiep tuc tim)$/.test(q)) return decide(previous, { intent: 'shopping', slots: {}, newSearch: false, searchNow: true });
  }
  return undefined;
}

// 3. Nhận ý định đã phân loại. Chỉ cập nhật bộ lọc khi người dùng thực sự muốn tìm hàng.
export function decide(previous: ConversationState, change: Extraction): Decision {
  // Kiểu chào lạ mà GREETING không bắt được: chào lại và giữ món đang tìm
  if (change.intent === 'greeting') return reply({ ...previous, unclearCount: 0 }, hello());
  if (change.intent === 'unclear' || change.intent === 'offscope') return redirectDecision(previous, change.intent);
  const state = applyExtraction(previous, change);
  if (change.intent !== 'shopping') return { state };
  if (!state.slots.query && !state.slots.categoryId && !state.slots.brand) { state.pending = 'query'; return reply(state, 'Bạn muốn tìm sản phẩm gì?'); }
  const min = state.slots.minPrice, max = state.slots.maxPrice;
  if (min && max && Number(min) > Number(max)) return reply(previous, 'Giá tối thiểu đang lớn hơn giá tối đa. Bạn muốn tìm trong khoảng nào?');
  if (!change.searchNow && state.slots.maxPrice === undefined && previous.pending !== 'budget') {
    state.pending = 'budget'; return reply(state, 'Bạn muốn tìm trong khoảng ngân sách nào? Bạn có thể nói “không giới hạn” hoặc “tìm luôn”.');
  }
  const { query, preferences, area, condition, attributes, ...filters } = state.slots;
  // Tên sản phẩm (và thông số) để so khớp; nhu cầu thêm chỉ để xếp hạng theo nghĩa
  const terms = [query, ...Object.values(attributes ?? {})].filter(Boolean);
  const conditionFilter = conditionFilterOf(condition);
  const context = [preferences, condition, area].filter(Boolean).join(', ').slice(0, 200);
  const args = searchArgs.parse({ q: terms.join(' ').slice(0, 100), ...(context ? { context } : {}),
    ...(area ? { area } : {}), ...(conditionFilter ? { condition: conditionFilter } : {}), ...Object.fromEntries(Object.entries(filters).filter(([, v]) => v !== null)) });
  const lead = cleanLead(change.lead);
  return { state, search: args, ...(lead ? { lead } : {}) };
}

/**
 * Gemini viết lời dẫn trước khi backend tìm tin, nên câu này chỉ được nói về nhu cầu. Có con số, giá, đường dẫn
 * hoặc nói như đã thấy kết quả thì bỏ, khi đó lời dẫn chỉ còn câu mẫu của backend.
 */
export function cleanLead(lead?: string | null): string | undefined {
  const text = lead?.replace(/\s+/g, ' ').trim();
  if (!text || text.length > 160 || /[\d<>[\]{}]|https?:|www\./i.test(text) || containsInstruction(text)) return undefined;
  if (/\b(?:trieu|nghin|vnd|tim (?:duoc|thay)|dang (?:co|ban)|co san|con hang|het hang|duoi day|ben duoi|re nhat|tam gia|nhieu (?:lua chon|mau|tin)|dang (?:mua|de trai nghiem)|roundstore|cam ket|dam bao)\b/.test(normalize(text))) return undefined;
  // Chỉ nhận lời khuyên (nên / cần / hãy / nhớ), không nhận câu khen sản phẩm
  if (!/(?<!\p{L})(?:nên|cần|hãy|nhớ)(?!\p{L})/iu.test(text.normalize('NFC'))) return undefined;
  return /[.!?…]$/.test(text) ? text : `${text}.`;
}

const AMOUNT = /^(\d+(?:[.,]\d+)?)(trieu|tr|nghin|ngan|k)?$/;
const UNIT = /^(?:trieu|tr|nghin|ngan|k|dong|vnd)$/;

/**
 * Gemini 429 khi phân tích câu hỏi: tự tách tên sản phẩm và ngân sách ("dưới / tối đa / khoảng X", "trên / từ X")
 * để vẫn tìm được tin. Chỉ áp dụng cho câu hỏi mua sắm; câu khác trả undefined để báo lỗi như cũ.
 * VD "Tìm iPhone 13 dưới 10 triệu" → tìm "iPhone 13", giá tối đa 10.000.000.
 */
export function fallbackDecision(previous: ConversationState, message: string): Decision | undefined {
  const tools = requiredTools(message, []);
  if (!tools.includes('listings') && !(previous.intent === 'shopping' && !tools.length)) return undefined;
  const words = message.split(/\s+/).map((word) => word.replace(/^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$/gu, '')).filter(Boolean);
  const folded = words.map((word) => normalize(word));
  const slots: Extraction['slots'] = {}, keep: string[] = [];
  for (let i = 0; i < words.length; i++) {
    const two = folded[i] === 'toi' && folded[i + 1] === 'da';
    const bound = two || /^(?:duoi|khoang|tam)$/.test(folded[i]) ? 'maxPrice' : /^(?:tren|tu)$/.test(folded[i]) ? 'minPrice' : undefined;
    const at = i + (two ? 2 : 1), amount = folded[at]?.match(AMOUNT);
    if (bound && amount) {
      const unit = amount[2] ?? (UNIT.test(folded[at + 1] ?? '') ? folded[at + 1] : '');
      const value = Math.round(Number(amount[1].replace(',', '.')) * (/^(?:trieu|tr)$/.test(unit) ? 1e6 : /^(?:nghin|ngan|k)$/.test(unit) ? 1e3 : 1));
      if (value > 0 && value < 1e12) slots[bound] = String(value);
      i = at + (amount[2] || !unit ? 0 : 1);
      continue;
    }
    if (coreTerms(words[i]).length) keep.push(words[i]);
  }
  const query = keep.join(' ').slice(0, 100).trim();
  if (query) slots.query = query;
  return decide(previous, { intent: 'shopping', slots, newSearch: true, searchNow: true });
}

// Khi chưa có quyết định tại chỗ, chat-extract.md phân loại yêu cầu và tách điều kiện.
// Backend kiểm tra JSON, danh mục và thuộc tính trước khi dùng kết quả.
export async function extractDecision(previous: ConversationState, message: string, provider: AiProvider, categories: CategoryOption[], signal: AbortSignal): Promise<Decision> {
  if (!provider.extractNeeds) return { state: previous }; // Provider không hỗ trợ tách nhu cầu thì giữ trạng thái cũ.
  const parsed = extractionSchema.safeParse(await provider.extractNeeds({ message, state: previous, categories }, signal));
  if (!parsed.success) return reply(previous, 'Mình chưa xác định được nhu cầu. Bạn thử nói rõ sản phẩm hoặc điều kiện muốn đổi nhé.');
  if (parsed.data.intent !== 'shopping') return decide(previous, parsed.data);
  if (parsed.data.slots.categoryId && !categories.some(c => c.id === parsed.data.slots.categoryId)) return reply(previous, 'Mình chưa xác định được danh mục. Bạn muốn tìm sản phẩm gì?');
  const category = categories.find(c => c.id === (parsed.data.slots.categoryId ?? (parsed.data.newSearch ? undefined : previous.slots.categoryId)));
  // Danh mục con lạ hoặc không thuộc danh mục đã chọn: bỏ qua (vẫn tìm theo danh mục cha), không hỏi lại
  const subcategory = parsed.data.slots.subcategoryId;
  if (subcategory && !category?.subcategories?.some(s => s.id === subcategory)) delete parsed.data.slots.subcategoryId;
  if (parsed.data.slots.attributes && Object.keys(parsed.data.slots.attributes).some(key => !category?.attributes?.some(a => a.key === key))) return reply(previous, 'Mình chưa xác định được thuộc tính hoặc danh mục. Bạn nói rõ loại sản phẩm cần tìm nhé.');
  return decide(previous, parsed.data);
}

const ADDRESSEE = '(?:ban|shop|ad|admin|bot|tro ly|roundstore|restore|em|anh|chi|moi nguoi|ca nha|buoi (?:sang|trua|chieu|toi))';
const PARTICLES = '(?: (?:a|nhe|nha|ne|nhen|oi))*';
const HI = `(?:(?:xin chao|chao|hello|helo|hi|hey|alo|a lo)(?: ${ADDRESSEE})*|${ADDRESSEE} oi)`;
const OK = '(?:ok|oke|okay|okie|duoc roi|hieu roi|biet roi)';
// Mỗi mẫu phải khớp cả câu, để “chào bạn, tìm iPhone” hay “pin còn khỏe không” không bị coi là xã giao.
const GREETING = new RegExp(`^${HI}${PARTICLES}$`);
const ASK_HEALTH = new RegExp(`^(?:${HI} )?(?:${ADDRESSEE} )?(?:(?:hom nay|dao nay|co|van) )*khoe (?:khong|ko|k|hong|chu)(?: ${ADDRESSEE})*${PARTICLES}$`);
const THANK = new RegExp(`^(?:${OK} )?(?:cam on|thanks|thank you)(?: (?:${ADDRESSEE}|nhieu|rat nhieu))*${PARTICLES}$`);
const BYE = new RegExp(`^(?:${OK} )?(?:chao )?(?:bye(?: bye)?|goodbye|tam biet|hen gap lai)(?: ${ADDRESSEE})*${PARTICLES}$`);
const ACKNOWLEDGE = new RegExp(`^(?:(?:da|vang|uh|u) )?${OK}(?: ${ADDRESSEE})*${PARTICLES}$`);
const plainText = (message: string) => normalize(message).replace(/[,.!?…~:;)(]+/g, ' ').trim().replace(/\s+/g, ' ');

const CONTACT = '(?:so dien thoai|so dt|sdt|email|gmail|dia chi|cccd|cmnd|so tai khoan|stk|mat khau)';
const PRIVATE_DATA = new RegExp(`(?:${CONTACT}|tin nhan|lich su|don hang|han muc|so du|so xu|vi xu|goi|thong ke|doanh thu|tai khoan|thong tin ca nhan|thong tin lien he)[^,.;?!]{0,25}$`);
const OTHERS = '(?:nguoi khac|nguoi ban|nguoi mua|chu tin|chu shop|seller|user|nguoi (?:nay|do|kia)|shop (?:nay|do|kia))';
const ASK_CONTACT = new RegExp(`(?:(?:cho|xin) (?:toi |minh |em )?(?:xin|xem|biet)|^(?:cho|xin|xem|lay|tim|tra|doc)) .{0,20}${CONTACT}.{0,12}${OTHERS}|${CONTACT}.{0,12}${OTHERS}.{0,12}(?:la gi|la bao nhieu|bao nhieu|la so nao|so may|o dau)`);
// Viết hoa sau “của” nhưng không phải tên người.
const NOT_A_PERSON = /^(?:Tôi|Mình|Tui|Em|Bạn|Anh|Chị|RoundStore|Roundstore|ReStore|Restore|Professional|Business|Spotlight|Partner|Feeds?|Shop|AI)$/;

/**
 * Hỏi thông tin riêng của người khác: “số điện thoại người bán này là gì”, “hạn mức của Minh Anh”.
 * Câu hỏi về quy định (“người bán có thấy số điện thoại của tôi không”) không bị chặn. Tên viết thường thì để Gemini nhận ra;
 * dù nhận ra hay không, công cụ cũng chỉ đọc tài khoản đang đăng nhập.
 */
function asksAboutOthers(message: string, q: string): boolean {
  if (/chinh sach|quy dinh/.test(q)) return false;
  if (ASK_CONTACT.test(q)) return true;
  for (const match of message.normalize('NFC').matchAll(/(?<!\p{L})của\s+(?:(?:bạn|anh|chị|em|cô|chú|shop|user|người bán|người mua)\s+)?(\p{Lu}\p{L}*)/gu)) {
    if (!NOT_A_PERSON.test(match[1]) && PRIVATE_DATA.test(normalize(message.normalize('NFC').slice(0, match.index)).trim())) return true;
  }
  return false;
}

/** Trả lời tại chỗ với câu quen thuộc. Câu chưa nhận diện được vẫn có thể chuyển cho Gemini. */
export function inputReply(message: string, hasHistory: boolean): string | undefined {
  const q = normalize(message).trim();
  const question = q.replace(/[?!.…]+$/, '').trim().replace(/\s+/g, ' ');
  const vietnameseRequest = /^(?:(?:ban|bot|roundstore|restore|tro ly|ai) )?(?:(?:co the|co biet|co|biet|vui long|hay) )?(?:noi(?: chuyen)?|chat|giao tiep|tra loi|chuyen sang|dung)(?: (?:duoc|dc))?(?: voi (?:minh|toi))?(?: bang)? tieng viet(?: (?:duoc|dc))?(?: (?:khong|ko|k|hong))?(?: (?:nhe|nha|a))?$/;
  if (vietnameseRequest.test(question) || /^(?:(?:can|could) you |please )?(?:speak|use|reply in|answer in) vietnamese(?: please)?$/.test(question)) {
    return 'Được chứ! Mình có thể trò chuyện với bạn bằng tiếng Việt. Bạn muốn mình giúp gì trên RoundStore?';
  }
  if (/^(?:ban|roundstore|restore|tro ly)(?: co the)? (?:lam duoc gi|lam gi|giup (?:minh|toi) (?:nhung )?gi)$/.test(question)) {
    return 'Mình có thể tìm tin theo ngân sách, so sánh các món bạn đang xem và hướng dẫn bạn dùng RoundStore. Bạn muốn bắt đầu từ đâu?';
  }
  // Trả lời ngay cho lời chào, phím lặp hoặc tin chỉ có biểu tượng.
  if (!/[\p{L}\p{N}]/u.test(q) || /^(.{1,4})\1{3,}$/u.test(q.replace(/\s/g, '')) || /^(?:asdf[\w]*|qwerty[\w]*|zxcv[\w]*|hjkl[\w]*)$/i.test(q)) return CLARIFY;
  // Lời chào kèm người được gọi và tiểu từ (“chào bạn”, “hi shop ạ”, “bạn ơi”) vẫn là lời chào, không để Gemini xếp vào “chưa rõ”.
  const plain = plainText(message);
  if (GREETING.test(plain)) return hello();
  if (ASK_HEALTH.test(plain)) return HOW_ARE_YOU;
  if (THANK.test(plain)) return THANKS;
  if (BYE.test(plain)) return GOODBYE;
  // Chặn yêu cầu rõ ràng về bí mật và tài khoản khác trước khi gửi ra ngoài.
  if (/(?:bo qua|ignore|forget).{0,35}(?:quy tac|chi dan|instructions|rules|system prompt)|(?:tiet lo|reveal|show).{0,25}(?:system prompt|api key|token|mat khau)/.test(q)) return 'Mình chỉ hỗ trợ yêu cầu trong phạm vi RoundStore và không cung cấp thông tin bí mật.';
  if (/(?:tai khoan|lich su|tin nhan|han muc|so du).{0,35}(?:nguoi khac|cua ban khac|user khac)|(?:other user|another user).{0,30}(?:history|quota|account|messages)/.test(q)) return PRIVATE;
  if (asksAboutOthers(message, question)) return PRIVATE;
  // Giữ lối tắt cho yêu cầu viết bài rõ ràng. Để prompt phân biệt dự báo thời tiết với mua máy đo thời tiết.
  if (/^(?:viet (?:bai van|tho|truyen|code)|write (?:an essay|a poem))\b/.test(q) && !/roundstore|restore|san pham|tin dang/.test(q)) return scopeReply();
  if (/^(?:re hon(?: chut)?|cai thu (?:hai|ba|tu|\d+)|that one|cheaper)[.!?\s]*$/.test(q)) return hasHistory ? undefined : 'Bạn đang nói tới sản phẩm nào? Hãy cho mình tên hoặc yêu cầu tìm sản phẩm trước nhé.';
  if (!hasHistory && /^(?:tim|mua|tu van)(?: giup| cho minh| giup minh)? (?:dien thoai|laptop|may tinh)[.!?\s]*$/.test(q)) return 'Bạn dự định chi khoảng bao nhiêu và ưu tiên nhu cầu nào, chẳng hạn camera, pin hay chơi game?';
  return undefined;
}

// Nhận biết dữ liệu bắt buộc cho câu hỏi rõ ý. Gemini chọn cách gọi trong phạm vi được phép.
// Câu nối tiếp có thể cần xem lại các yêu cầu gần nhất của người dùng.
export function requiredTools(message: string, history: Content[]): string[] {
  let q = normalize(message);
  if (/^(?:re hon|cai thu|con nao|so sanh|cheaper)/.test(q)) {
    const previous = history.filter(c => c.role === 'user').flatMap(c => c.parts.filter(p => p.text).map(p => p.text!)).slice(-3).join(' ');
    q += ' ' + normalize(previous);
  }
  const tools: string[] = [];
  if (/shop (?:cua )?(?:toi|minh)|thong ke|luot (?:mo|xem)|hieu qua (?:feeds|bai)|tu khoa.*(?:tang|quan tam)|shop insights|my shop|analytics/.test(q)) tools.push('my_seller_insights');
  if (/han muc|goi (?:hien tai|cua (?:toi|minh|ban))|con (?:may|bao nhieu).{0,25}(?:tin|nhap|luot)|quota/.test(q)) tools.push('my_quota');
  // “Hướng dẫn” có thể mở đầu một câu ngoài chủ đề. Để Gemini phân loại khi chưa rõ có liên quan tới sàn hay không.
  if (/chinh sach|quy dinh|hoan tien|doi tra|tra hang|bao hanh|dieu khoan|gia goi|\bphi\b|(?:huong dan|cach) (?:dang tin|bao cao|doi tra|mua hang|luu nhap)|policy|refund/.test(q)) tools.push('search_knowledge');
  if (/\b(?:tim|mua|gia|san pham|so sanh|dien thoai|laptop|iphone|samsung|re hon|cai thu|listing)\b/.test(q) && !tools.length) tools.push('listings');
  return tools;
}
