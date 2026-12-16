// Dùng Gemini và Qdrant thật. Chỉ đọc danh mục và tin công khai, không lưu hội thoại.
import 'dotenv/config';
import { prisma } from '../src/lib/prisma.js';
import { configuredProvider } from '../src/features/ai/shared/gemini.provider.js';
import { emptyState } from '../src/features/ai/chat/services/chat-memory.js';
import { extractDecision } from '../src/features/ai/chat/services/chat-intent.js';
import { activeCategories } from '../src/features/ai/rag/repositories/category.repository.js';
import { listingVectorStore } from '../src/features/ai/rag/repositories/listing-vector.repository.js';
import { searchListings } from '../src/features/ai/rag/services/listings/listing-search.service.js';

async function trace() {
  const message = process.argv.slice(2).join(' ') || 'Tìm laptop cho sinh viên dưới 10 triệu ở Hà Nội';
  const signal = new AbortController().signal;
  const provider = configuredProvider();
  const categories = await activeCategories();
  console.log('1. Câu hỏi', message);
  const extract = provider.extractNeeds.bind(provider);
  provider.extractNeeds = async (...args) => {
    const json = await extract(...args);
    console.log('2. Gemini', JSON.stringify(json, null, 2));
    return json;
  };
  const decision = await extractDecision(emptyState(), message, provider, categories, signal);
  if (!decision.search) {
    console.log(decision.reply?.text ?? 'Câu hỏi không tạo yêu cầu tìm sản phẩm.');
    return;
  }
  console.log('3. Điều kiện tìm', JSON.stringify(decision.search));
  const store = listingVectorStore();
  const search = store.search.bind(store);
  store.search = async (...args) => {
    const [vector, , offset] = args;
    if (!offset) console.log('4. Vector', vector.length, 'chiều, 5 giá trị đầu', vector.slice(0, 5));
    const hits = await search(...args);
    console.log('5. Qdrant', hits.length, 'ứng viên, điểm RRF đầu trang', hits.slice(0, 5).map(hit => hit.score));
    return hits;
  };
  const listings = await searchListings(decision.search, provider, signal, store);
  console.log('6. Sau khi kiểm tra PostgreSQL', listings.length, 'tin');
}

try {
  await trace();
} catch (error) {
  console.error('Trace dừng', error instanceof Error && 'code' in error ? error.code : 'Kiểm tra cấu hình và kết nối');
  process.exitCode = 1;
} finally {
  await prisma.$disconnect();
}
