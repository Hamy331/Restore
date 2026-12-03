import type { AssistantEvent } from '../assistant.type.js';
import type { ToolSession } from './tools.service.js';
import { decide, type Decision } from './dialogue.service.js';
import { detailsReply, searchReply } from './shopping-reply.service.js';

export async function executeShopping(decision: Decision, session: ToolSession, emit: ((event: AssistantEvent) => void) | undefined, signal: AbortSignal) {
  if (decision.cheaper) {
    emit?.({ type: 'status', stage: 'reading_listings' });
    const data = await session.execute('listing_details', { ids: [decision.cheaper] }) as { items: { price: string }[] };
    signal.throwIfAborted();
    session.reply.listings = [];
    if (!data.items.length) {
      decision.state.selected = [];
      session.reply.text = 'Tin được chọn không còn khả dụng. Bạn chọn tin khác hoặc tìm lại nhé.'; return;
    }
    const maxPrice = Math.min(Math.ceil(Number(data.items[0].price)) - 1, Number(decision.state.slots.maxPrice ?? Infinity));
    if (maxPrice < 0 || (decision.state.slots.minPrice && Number(decision.state.slots.minPrice) > maxPrice)) {
      session.reply.text = 'Không thể tìm rẻ hơn với mức giá tối thiểu hiện tại. Bạn muốn đổi khoảng giá không?'; return;
    }
    decision.state.slots.maxPrice = String(maxPrice);
    const search = decide(decision.state, { intent: 'shopping', slots: {}, newSearch: false, searchNow: true });
    decision.search = search.search;
    if (!decision.search) { session.reply.text = 'Bạn muốn tìm rẻ hơn loại sản phẩm nào?'; return; }
  }
  const tool = decision.details ? 'listing_details' : 'search_listings';
  emit?.({ type: 'status', stage: decision.details ? 'reading_listings' : 'searching_listings' });
  const data = await session.execute(tool, decision.details ? { ids: decision.details } : decision.search) as { items: Record<string, unknown>[] };
  signal.throwIfAborted();
  if (!decision.details) {
    decision.state.results = session.reply.listings.map(item => item.id);
    decision.state.selected = [];
    const reply = searchReply(decision.state.slots, session.reply.listings);
    session.reply.text = reply.text;
    if (reply.suggestions) session.reply.suggestions = reply.suggestions;
  } else {
    const visible = new Set(session.reply.listings.map(item => item.id));
    decision.state.selected = decision.state.selected.filter(id => visible.has(id));
    session.reply.text = detailsReply(data.items as Parameters<typeof detailsReply>[0], decision.details.length);
  }
  session.reply.text = session.reply.text.slice(0, 8000);
}
