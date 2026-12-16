import { toListingDto, type ListingRecord } from '../../../../listings/listing.dto.js';
import type { VectorStore } from '../../rag.type.js';
import type { AiProvider } from '../../../shared/ai.type.js';
import { SEARCH_LIMITS } from '../../../ai.config.js';
import { listingVectorStore } from '../../repositories/listing-vector.repository.js';
import * as repository from '../../repositories/listing-index.repository.js';
import type { ListingSearchInput } from '../../repositories/listing-index.repository.js';
import { coreTerms, listingHash, matchesListingBrand, termMatch } from './listing-source.service.js';
import { categoryMetadata } from '../../repositories/category.repository.js';
import { findSubcategory } from '../../../../catalog/category-tree.js';

export type FoundListing = ReturnType<typeof toListingDto> & { match: 'exact' | 'related' };

/**
 * Tìm tin cho trợ lý: Qdrant (theo nghĩa + theo chữ) rồi kiểm lại bằng SQL (còn hiển thị, đúng giá, đúng danh mục / danh mục con).
 * Chỉ giữ tin có tên sản phẩm cần tìm trong tiêu đề / thuộc tính; khi đã lọc đúng danh mục con thì giữ cả tin cùng loại
 * (match = related, xếp sau tin khớp tên). Nhờ vậy "iPhone" không ra sách, "laptop cho sinh viên" không ra sách cho sinh viên.
 */
export async function searchListings(input: ListingSearchInput, provider: AiProvider, signal: AbortSignal, store?: VectorStore): Promise<FoundListing[]> {
  // 1. Nếu chỉ có bộ lọc, tìm trực tiếp trong SQL để tránh tạo vector từ chuỗi rỗng.
  if (!input.q.trim()) return keywordListings(input);
  const { grade, sameType } = await grader(input);
  store ??= listingVectorStore();
  // 2. Gemini tạo vector từ tên món và nhu cầu. Qdrant nhận thêm input.q riêng để tìm theo từ khóa.
  const vector = await provider.embed([input.q, input.context].filter(Boolean).join(' — '), signal);
  const found: ListingRecord[] = [];
  for (let offset = 0; offset < SEARCH_LIMITS.candidates; offset += SEARCH_LIMITS.pageSize) {
    const hits = await store.search(vector, provider.embeddingModel, offset, signal, input.q, {
      minPrice: input.minPrice ? Number(input.minPrice) : undefined,
      maxPrice: input.maxPrice ? Number(input.maxPrice) : undefined,
      categoryId: input.categoryId,
    });
    // 3. Dùng ID từ Qdrant để kiểm tra lại tin đang hiển thị, giá và danh mục trong PostgreSQL.
    const rows = await repository.findCurrentCandidates(hits.map((hit) => hit.id), provider.embeddingModel, store.collection, input);
    const byPoint = new Map(rows.map((row) => [row.pointId, row]));
    for (const hit of hits) {
      const row = byPoint.get(hit.id);
      if (row && listingHash(row.listing) === row.sourceHash && matchesListingBrand(row.listing, input.brand)) found.push(row.listing);
    }
    // 4. Đủ tin khớp tên thì dừng. Nếu chưa đủ, đọc tiếp để tìm các tin đúng ở thứ hạng thấp hơn.
    if (found.filter((row) => grade(row) === 2).length >= SEARCH_LIMITS.results || hits.length < SEARCH_LIMITS.pageSize) break;
  }
  return rank(found, grade, sameType);
}

/**
 * Tìm không cần Gemini: lấy tin mới nhất đúng bộ lọc (giá, danh mục, tỉnh) bằng SQL rồi chỉ giữ tin có tên sản phẩm
 * trong tiêu đề / thuộc tính. Dùng khi câu tìm rỗng, hoặc khi Gemini 429 lúc tạo vector cho câu tìm.
 */
export async function keywordListings(input: ListingSearchInput): Promise<FoundListing[]> {
  const { grade, sameType } = await grader(input);
  const rows = await repository.browse(input);
  return rank(rows.filter((row) => matchesListingBrand(row, input.brand)), grade, sameType);
}

async function grader(input: ListingSearchInput) {
  const terms = coreTerms(input.q);
  const sameType = !!(input.categoryId && input.subcategoryId);
  // Tên danh mục con (VD "Laptop") tính như một phần tên tin: MacBook trong danh mục Laptop khớp "laptop"
  const typeName = sameType ? subcategoryName((await categoryMetadata([input.categoryId])).get(input.categoryId!), input.subcategoryId!) : '';
  return { sameType, grade: (row: ListingRecord) => termMatch({ ...row, title: `${row.title} ${typeName}` }, terms) };
}

function rank(rows: ListingRecord[], grade: (row: ListingRecord) => number, sameType: boolean): FoundListing[] {
  const graded = rows.map((row) => ({ row, grade: grade(row) })).filter((item) => item.grade > 0 || sameType);
  const exact = graded.filter((item) => item.grade === 2), related = graded.filter((item) => item.grade < 2);
  return [...exact, ...related].slice(0, SEARCH_LIMITS.results)
    .map(({ row, grade }) => ({ ...toListingDto(row), match: grade === 2 ? 'exact' as const : 'related' as const }));
}

function subcategoryName(metadata: unknown, id: string) {
  const name = findSubcategory(metadata, id)?.name;
  if (typeof name === 'string') return name;
  return name && typeof name === 'object' ? Object.values(name).filter((value) => typeof value === 'string').join(' ') : '';
}
