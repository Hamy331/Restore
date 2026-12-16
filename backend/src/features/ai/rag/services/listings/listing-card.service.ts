import { effectiveMetadata } from '../../../../catalog/category-tree.js';
import { foldVietnamese } from '../../../../../common/text/vietnamese.js';
import type { ListingCard } from '../../../shared/ai.type.js';

type Label = string | { vi?: string } | undefined;
type Attribute = { key: string; type?: string; label?: Label; unit?: string | null; options?: { value: string; label?: Label }[] };
type CardSource = {
  id: string; title: string; price: string; areaLabel: string; images?: string[] | null; condition?: string | null; isFree?: boolean;
  subcategoryId?: string | null; categoryId?: string | null; attributes?: unknown; match?: 'exact' | 'related';
};

const text = (label: Label) => (typeof label === 'string' ? label : label?.vi);
// Hãng, dòng máy thường đã có trong tiêu đề
const SKIP = new Set(['brand', 'model']);

/** Giá trị thuộc tính đã đổi sang nhãn tiếng Việt, VD storage "128gb" → "Dung lượng: 128 GB", battery_health 89 → "Tình trạng pin: 89%" */
export function attributeLines(attributes: unknown, metadata: unknown, subcategoryId?: string | null) {
  const values = (attributes && typeof attributes === 'object' ? attributes : {}) as Record<string, unknown>;
  const lines: { key: string; text: string }[] = [];
  for (const attribute of (effectiveMetadata(metadata, subcategoryId).attributes ?? []) as Attribute[]) {
    const raw = values[attribute.key];
    if (raw === undefined || raw === null || raw === '' || raw === false || raw === 'other') continue;
    const name = text(attribute.label) ?? attribute.key;
    const option = (value: unknown) => text(attribute.options?.find((item) => item.value === value)?.label) ?? String(value);
    const value = attribute.type === 'boolean' ? (raw === true ? name : '')
      : Array.isArray(raw) ? raw.filter((item) => item !== 'other').map(option).join(', ')
      : attribute.type === 'number' && attribute.unit ? `${raw}${attribute.unit === '%' ? '%' : ` ${attribute.unit}`}`
      : option(raw);
    if (!value) continue;
    lines.push({ key: attribute.key, text: attribute.type === 'boolean' || foldVietnamese(value).includes(foldVietnamese(name)) ? value : `${name}: ${value}` });
  }
  return lines;
}

/** Tối đa 3 thông số nổi bật cho thẻ tin: bỏ hãng / dòng máy và thông số đã nằm trong tiêu đề */
export function highlights(listing: Pick<CardSource, 'title' | 'attributes' | 'subcategoryId'>, metadata: unknown) {
  // So không tính khoảng trắng: tiêu đề "128GB" đã có thông số "128 GB"
  const compact = (text: string) => foldVietnamese(text).replace(/\s+/g, '');
  const title = compact(listing.title);
  return attributeLines(listing.attributes, metadata, listing.subcategoryId)
    .filter((line) => !SKIP.has(line.key) && line.text.length <= 40 && !title.includes(compact(line.text.replace(/^[^:]+:\s*/, ''))))
    .slice(0, 3).map((line) => line.text);
}

export function toCard(listing: CardSource, metadata: unknown): ListingCard {
  return {
    id: listing.id, title: listing.title, price: listing.price, areaLabel: listing.areaLabel,
    image: listing.images?.[0] ?? null, condition: listing.condition ?? null, isFree: !!listing.isFree,
    highlights: highlights(listing, metadata), ...(listing.match ? { match: listing.match } : {}),
  };
}
