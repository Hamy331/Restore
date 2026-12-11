import type { ListingCard } from '../assistant.type.js';
import type { ConversationState } from './conversation-state.js';
import { provinceNameOf } from './listing-area.service.js';

type Slots = ConversationState['slots'];
type Details = ListingCard & { description?: string; condition?: string | null; specs?: string[] };

const CONDITIONS: Record<string, string> = {
  NEW: 'Mới tinh', LIKE_NEW: 'Như mới', USED_GOOD: 'Ít sử dụng', USED_FAIR: 'Đã sử dụng', FOR_PARTS: 'Sử dụng nhiều',
};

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
  const brand = slots.brand && !query.toLowerCase().includes(slots.brand.toLowerCase()) ? ` ${slots.brand}` : '';
  return query + brand;
}

/**
 * Lời dẫn cho kết quả tìm: nói rõ có bao nhiêu tin đúng sản phẩm hỏi, tin cùng loại để tham khảo, hoặc chưa có tin nào.
 * Thông tin từng tin nằm trên thẻ (ảnh, giá, tình trạng, thông số) nên lời dẫn không liệt kê lại, không ghi mã tin.
 */
export function searchReply(slots: Slots, cards: ListingCard[]): { text: string; suggestions?: string[] } {
  const exact = cards.filter((card) => card.match !== 'related').length, related = cards.length - exact;
  const province = provinceNameOf(slots.area);
  const what = `${subject(slots)}${budget(slots)}${province ? ` ở ${province}` : ''}`;
  if (!cards.length) {
    return {
      text: `Hiện chưa có tin ${what} nào đang bán trên RoundStore.${slots.minPrice || slots.maxPrice ? ' Bạn thử nới ngân sách hoặc đổi sản phẩm khác nhé.' : ' Bạn thử đổi tên sản phẩm hoặc quay lại sau nhé.'}`,
      suggestions: slots.minPrice || slots.maxPrice ? ['Không giới hạn ngân sách', 'Bắt đầu lại'] : ['Bắt đầu lại'],
    };
  }
  const lines = [exact
    ? `Mình tìm được ${exact} tin ${what} đang bán${related ? `, kèm ${related} tin cùng loại để bạn tham khảo` : ''}:`
    : `Hiện chưa có tin ${what} đúng như bạn tìm. Đây là ${related} tin cùng loại gần nhất:`];
  if (slots.preferences) lines.push(`Mình đã ưu tiên tin hợp với nhu cầu “${slots.preferences}”. Bạn mở tin để xem kỹ thông số nhé.`);
  return { text: lines.join('\n'), suggestions: cards.length >= 2 ? ['So sánh cái 1 và cái 2', 'Xem chi tiết cái 1'] : ['Xem chi tiết cái 1'] };
}

/** Chi tiết / so sánh các tin đã chọn: mỗi tin một khối gồm giá, tình trạng, thông số đã đổi nhãn và đoạn đầu mô tả */
export function detailsReply(items: Details[], requested: number) {
  if (!items.length) return 'Tin bạn chọn không còn hiển thị. Bạn chọn tin khác hoặc tìm lại nhé.';
  const blocks = items.map((item, index) => {
    const head = [price(item), item.condition ? CONDITIONS[item.condition] : '', item.areaLabel].filter(Boolean).join(' · ');
    const description = (item.description ?? '').replace(/\s+/g, ' ').trim();
    return [`${items.length > 1 ? `${index + 1}. ` : ''}${item.title}`, head, ...(item.specs?.length ? [item.specs.join(' · ')] : []),
      ...(description ? [description.length > 220 ? `${description.slice(0, 220)}…` : description] : [])].join('\n');
  });
  const intro = items.length > 1 ? `So sánh nhanh ${items.length} tin bạn chọn:` : 'Thông tin chính của tin bạn chọn:';
  return [intro, ...blocks, ...(items.length < requested ? ['Một số tin đã không còn hiển thị.'] : [])].join('\n\n');
}
