import type { AssistantEvent } from '../chat.type.js';
import type { ToolSession } from './chat-tools.js';
import { decide, type Decision } from './chat-intent.js';
import type { ListingCard } from '../../shared/ai.type.js';
import type { ConversationState } from './chat-memory.js';
import { provinceNameOf } from '../../rag/services/listings/listing-area.service.js';
import { CONDITION_NAMES, conditionNameOf } from '../../rag/services/listings/listing-condition.service.js';

type Slots = ConversationState['slots'];
type Details = ListingCard & { description?: string; condition?: string | null; specs?: string[] };

/** Nhánh mua sắm của handleDecision(). Đọc từ trên xuống để theo dõi một lượt hỏi. */
export async function executeShopping(
  decision: Decision,
  session: ToolSession,
  emit: ((event: AssistantEvent) => void) | undefined,
  signal: AbortSignal,
) {
  // 1. Nếu người dùng nói “rẻ hơn”, đọc lại giá hiện tại của tin đã chọn.
  // Với câu tìm thông thường hoặc yêu cầu xem chi tiết, đi thẳng đến bước 2.
  if (decision.cheaper) {
    emit?.({ type: 'status', stage: 'reading_listings' });
    const data = await session.execute('listing_details', { ids: [decision.cheaper] }) as { items: { price: string }[] };
    signal.throwIfAborted();
    // Tin này chỉ dùng làm mốc giá. Bỏ thẻ vừa đọc để lát nữa chỉ hiển thị kết quả mới.
    session.reply.listings = [];
    if (!data.items.length) {
      decision.state.selected = [];
      session.reply.text = 'Tin được chọn không còn khả dụng. Bạn chọn tin khác hoặc tìm lại nhé.';
      return;
    }

    // Giá mới phải thấp hơn giá tin đã chọn ít nhất 1 đồng và vẫn trong ngân sách cũ.
    const maxPrice = Math.min(Math.ceil(Number(data.items[0].price)) - 1, Number(decision.state.slots.maxPrice ?? Infinity));
    if (maxPrice < 0 || (decision.state.slots.minPrice && Number(decision.state.slots.minPrice) > maxPrice)) {
      session.reply.text = 'Không thể tìm rẻ hơn với mức giá tối thiểu hiện tại. Bạn muốn đổi khoảng giá không?';
      return;
    }

    // Giữ các điều kiện khác và tạo lại yêu cầu tìm kiếm với giá trần mới.
    decision.state.slots.maxPrice = String(maxPrice);
    const search = decide(decision.state, { intent: 'shopping', slots: {}, newSearch: false, searchNow: true });
    decision.search = search.search;
    if (!decision.search) {
      session.reply.text = 'Bạn muốn tìm rẻ hơn loại sản phẩm nào?';
      return;
    }
  }

  // 2. Chọn công cụ theo yêu cầu, rồi báo tiến trình để giao diện cập nhật.
  const tool = decision.details ? 'listing_details' : 'search_listings';
  emit?.({ type: 'status', stage: decision.details ? 'reading_listings' : 'searching_listings' });

  // 3. F12 vào execute() trong chat-tools.ts để xem cách lấy dữ liệu.
  // Công cụ trả về items và điền các thẻ sản phẩm vào session.reply.listings.
  const args = decision.details ? { ids: decision.details } : decision.search;
  const data = await session.execute(tool, args) as { items: Details[] };
  signal.throwIfAborted();

  if (!decision.details) {
    // 4a. Tìm sản phẩm. Lưu ID theo thứ tự hiển thị để hiểu “cái thứ hai” ở lượt sau.
    // Danh sách đã thay đổi nên bỏ lựa chọn cũ.
    decision.state.results = session.reply.listings.map(item => item.id);
    decision.state.selected = [];

    // Số tin và gợi ý lấy từ các thẻ vừa tìm được. Câu về nhu cầu (lead) có sẵn từ lượt đọc câu hỏi, không gọi Gemini thêm.
    const reply = searchReply(decision.state.slots, session.reply.listings, decision.lead);
    session.reply.text = reply.text;
    if (reply.suggestions) session.reply.suggestions = reply.suggestions;
  } else {
    // 4b. Xem chi tiết hoặc so sánh. Chỉ giữ lựa chọn còn hiển thị.
    const visible = new Set(session.reply.listings.map(item => item.id));
    decision.state.selected = decision.state.selected.filter(id => visible.has(id));
    session.reply.text = detailsReply(data.items, decision.details.length);
  }

  // 5. Giới hạn độ dài câu trả lời trước khi chat.service.ts lưu và trả về cho app.
  session.reply.text = session.reply.text.slice(0, 8000);
}

/**
 * Lời dẫn cho kết quả tìm: nói rõ có bao nhiêu tin đúng sản phẩm hỏi, tin cùng loại để tham khảo, hoặc chưa có tin nào.
 * Thông tin từng tin nằm trên thẻ (ảnh, giá, tình trạng, thông số) nên lời dẫn không liệt kê lại, không ghi mã tin.
 */
export function searchReply(slots: Slots, cards: ListingCard[], lead?: string): { text: string; suggestions?: string[] } {
  // Đếm riêng tin khớp tên và tin cùng loại để người dùng biết kết quả nào chỉ để tham khảo.
  const exact = cards.filter((card) => card.match !== 'related').length;
  const related = cards.length - exact;
  const province = provinceNameOf(slots.area);
  const condition = conditionNameOf(slots.condition);
  const what = `${subject(slots)}${condition ? ` ${condition}` : ''}${budget(slots)}${province ? ` ở ${province}` : ''}`;

  // Nếu không có tin, dựa vào tình trạng và ngân sách đang lọc để gợi ý cách tìm lại.
  if (!cards.length) {
    const priced = !!(slots.minPrice || slots.maxPrice);
    const hint = condition ? `bỏ lọc tình trạng${priced ? ' hoặc nới ngân sách' : ''}`
      : priced ? 'nới ngân sách hoặc đổi sản phẩm khác' : 'đổi tên sản phẩm hoặc quay lại sau';
    return {
      text: `Hiện chưa có tin ${what} nào đang bán trên RoundStore. Bạn thử ${hint} nhé.`,
      suggestions: [...(condition ? ['Tình trạng nào cũng được'] : []), ...(priced ? ['Không giới hạn ngân sách'] : []), 'Bắt đầu lại'],
    };
  }

  // Nếu có tin, thêm lời dẫn và gợi ý thao tác theo số thẻ đang hiển thị.
  const lines = [exact
    ? `Mình tìm được ${exact} tin ${what} đang bán${related ? `, kèm ${related} tin cùng loại để bạn tham khảo` : ''}:`
    : `Hiện chưa có tin ${what} đúng như bạn tìm. Đây là ${related} tin cùng loại gần nhất:`];
  if (lead) lines.unshift(lead);
  else if (slots.preferences) lines.push(`Mình đã ưu tiên tin hợp với nhu cầu “${slots.preferences}”. Bạn mở tin để xem kỹ thông số nhé.`);
  return { text: lines.join('\n'), suggestions: cards.length >= 2 ? ['So sánh cái 1 và cái 2', 'Xem chi tiết cái 1'] : ['Xem chi tiết cái 1'] };
}

/** Chi tiết / so sánh các tin đã chọn: mỗi tin một khối gồm giá, tình trạng, thông số đã đổi nhãn và đoạn đầu mô tả */
export function detailsReply(items: Details[], requested: number) {
  if (!items.length) return 'Tin bạn chọn không còn hiển thị. Bạn chọn tin khác hoặc tìm lại nhé.';

  // Mỗi tin có một khối thông tin. Rút gọn mô tả dài để dễ đọc khi so sánh.
  const blocks = items.map((item, index) => {
    const head = [price(item), item.condition ? CONDITION_NAMES[item.condition] : '', item.areaLabel].filter(Boolean).join(' · ');
    const description = (item.description ?? '').replace(/\s+/g, ' ').trim();
    return [`${items.length > 1 ? `${index + 1}. ` : ''}${item.title}`, head, ...(item.specs?.length ? [item.specs.join(' · ')] : []),
      ...(description ? [description.length > 220 ? `${description.slice(0, 220)}…` : description] : [])].join('\n');
  });

  // Báo cho người dùng nếu một số tin họ chọn không còn hiển thị.
  const intro = items.length > 1 ? `So sánh nhanh ${items.length} tin bạn chọn:` : 'Thông tin chính của tin bạn chọn:';
  return [intro, ...blocks, ...(items.length < requested ? ['Một số tin đã không còn hiển thị.'] : [])].join('\n\n');
}

// Các hàm bên dưới định dạng thông tin dùng trong lời dẫn và phần chi tiết.
/** 10000000 → "10 triệu", 2500000 → "2,5 triệu", 500000 → "500 nghìn" */
export function money(value: string | number) {
  const amount = Number(value);
  const short = (n: number) => n.toLocaleString('vi-VN', { maximumFractionDigits: 1 });
  return amount >= 1e6 ? `${short(amount / 1e6)} triệu` : amount >= 1e3 ? `${short(amount / 1e3)} nghìn` : `${amount} đồng`;
}

const price = (card: ListingCard) => (card.isFree ? 'Miễn phí' : `${Number(card.price).toLocaleString('vi-VN')} đ`);

function budget(slots: Slots) {
  if (slots.minPrice && slots.maxPrice) return ` từ ${money(slots.minPrice)} đến ${money(slots.maxPrice)}`;
  if (slots.maxPrice) return ` dưới ${money(slots.maxPrice)}`;
  return slots.minPrice ? ` từ ${money(slots.minPrice)}` : '';
}

function subject(slots: Slots) {
  const query = slots.query?.trim() || 'sản phẩm';
  // Tránh lặp tên hãng khi câu tìm đã chứa thương hiệu.
  const brand = slots.brand && !query.toLowerCase().includes(slots.brand.toLowerCase()) ? ` ${slots.brand}` : '';
  return query + brand;
}
