import { createHash } from 'node:crypto';
import type { ListingRecord } from '../../../../listings/listing.dto.js';
import { normalizeKnowledge } from '../../../../content/content.validator.js';

type SearchableListing = Pick<ListingRecord, 'title' | 'description' | 'price' | 'categoryId' | 'condition' | 'attributes'>;
export function listingText(listing: SearchableListing) {
  // Public search fields only: never include the location object or account fields.
  return JSON.stringify({ title: listing.title, description: listing.description, price: listing.price.toString(),
    categoryId: listing.categoryId, condition: listing.condition, attributes: listing.attributes });
}
export const listingHash = (listing: SearchableListing) => createHash('sha256').update(listingText(listing)).digest('hex');

export function matchesListingBrand(row: SearchableListing, requested?: string) {
  if (!requested) return true;
  const brand = normalizeKnowledge(requested).replace(/[^a-z0-9]+/g, ' ').trim();
  const attributes = row.attributes as Record<string, unknown>;
  const stored = normalizeKnowledge(String(attributes?.brand ?? '')).replace(/[^a-z0-9]+/g, ' ').trim();
  if (stored) return stored === brand;
  const title = ` ${normalizeKnowledge(row.title).replace(/[^a-z0-9]+/g, ' ')} `;
  return !!brand && title.includes(` ${brand} `);
}

// Từ chung chung không nói lên loại sản phẩm: không dùng để so khớp tên tin
const GENERIC_TERMS = new Set(['cho', 'va', 'voi', 'cua', 'la', 'mot', 'cac', 'nhung', 'can', 'mua', 'tim', 'ban', 'gia', 're', 'tot',
  'dep', 'loai', 'nao', 'tai', 'de', 'duoc', 'hang', 'chinh', 'moi', 'cu', 'sinh', 'vien', 'hoc', 'nguoi', 'dung', 'san', 'pham', 'do']);

/** Từ khoá chính của câu tìm: bỏ dấu, bỏ từ chung chung (VD "laptop cho sinh viên" → ["laptop"]) */
export function coreTerms(query: string) {
  const words = foldWords(query).split(' ').filter((word) => word.length >= 2 && !GENERIC_TERMS.has(word));
  return [...new Set(words)];
}

/**
 * Tin có nhắc tới [terms] trong tiêu đề hoặc thuộc tính (hãng, model...) không: 2 = đủ mọi từ, 1 = ít nhất
 * một nửa số từ, 0 = ít hơn. Mô tả không tính vì hay nhắc sản phẩm khác ("ốp cho iPhone", "sách cho sinh viên").
 */
export function termMatch(listing: Pick<SearchableListing, 'title' | 'attributes'>, terms: string[]) {
  if (!terms.length) return 2;
  const values = Object.values((listing.attributes ?? {}) as Record<string, unknown>).filter((value) => typeof value === 'string' || typeof value === 'number');
  const text = ` ${foldWords([listing.title, ...values].join(' '))}`;
  const hits = terms.filter((term) => text.includes(` ${term}`)).length;
  return hits === terms.length ? 2 : hits * 2 >= terms.length ? 1 : 0;
}

const foldWords = (text: string) => normalizeKnowledge(text).replace(/[^a-z0-9]+/g, ' ').trim();
