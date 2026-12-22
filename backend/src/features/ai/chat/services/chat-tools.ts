import { z } from 'zod';
import { AppError } from '../../../../common/errors/app-error.js';
import { parse } from '../../../../common/validation/schemas.js';
import { keywordListings, searchListings, type FoundListing } from '../../rag/services/listings/listing-search.service.js';
import { isProviderRateLimit } from './rate-limit-fallback.js';
import { findVisible } from '../../../listings/repositories/listing.repository.js';
import { toListingDto } from '../../../listings/listing.dto.js';
import { getMyStore } from '../../../commerce/services/store.service.js';
import { retrieve } from '../../rag/services/rag.service.js';
import { detailsArgs, knowledgeArgs, noArgs, searchArgs } from '../chat.validator.js';
import type { AssistantReply } from '../chat.type.js';
import type { AiProvider, Declaration, ListingCard, Source } from '../../shared/ai.type.js';
import { redactValue } from '../../../../common/security/redaction.js';
import { containsInstruction } from '../../shared/ai-guard.js';
import { getInsights } from '../../../listings/services/insights.service.js';
import { postingQuota } from '../../../listings/services/posting-quota.service.js';
import { prisma } from '../../../../lib/prisma.js';
import { assertProfessional, professionalOf } from '../../../commerce/services/professional.service.js';
import { categoryMetadata } from '../../rag/repositories/category.repository.js';
import { attributeLines, toCard } from '../../rag/services/listings/listing-card.service.js';

const definitions = [
  { name: 'search_listings', description: 'Hybrid semantic and keyword search of available listings. Supply natural-language q plus separate brand, categoryId, area (city/province the user named), condition (only when the user asked for one; USED means any used item) and VND price filters, including constraints from prior turns.', schema: searchArgs },
  { name: 'listing_details', description: 'Read up to three public listings by IDs returned by search, to compare current details.', schema: detailsArgs },
  { name: 'my_quota', description: 'Read the signed-in user current plan, usage and remaining listing/draft quotas.', schema: noArgs },
  { name: 'my_seller_insights', description: 'Read the signed-in Professional seller analytics for the last seven complete Vietnam days and the preceding seven days: listing opens, top listings, distinct searchers and Feed reach. No user ID argument.', schema: noArgs },
  { name: 'search_knowledge', description: 'Retrieve approved RoundStore documentation. Empty sources means insufficient evidence; do not invent policy.', schema: knowledgeArgs },
] as const;

export const declarations: Declaration[] = definitions.map(({ name, description, schema }) => {
  const { $schema: _, ...parametersJsonSchema } = z.toJSONSchema(schema);
  return { name, description, parametersJsonSchema };
});

export function validateTool(name: string, args: unknown) {
  const tool = definitions.find((item) => item.name === name);
  if (!tool) throw new AppError(400, 'AI_TOOL_NOT_ALLOWED', 'Công cụ không được phép.');
  return parse(tool.schema, args);
}

export class ToolSession {
  readonly reply: AssistantReply = { text: '', listings: [], sources: [] };
  /** Mọi đoạn tài liệu tìm được trong lượt này. reply.sources chỉ gồm phần được dẫn (citations.ts) */
  knowledge: Source[] = [];
  /** Lượt này có lần tìm tin phải bỏ Gemini, tìm theo từ khoá */
  keywordFallback = false;
  constructor(private readonly userId: string, private readonly provider: AiProvider, private readonly signal: AbortSignal) {}

  async execute(name: string, args: unknown): Promise<unknown> {
    validateTool(name, args);
    switch (name) {
      case 'search_listings': {
        const input = parse(searchArgs, args);
        let found: FoundListing[], mode = 'hybrid';
        try {
          found = await searchListings(input, this.provider, this.signal);
        } catch (error) {
          // Gemini 429 khi tạo vector cho câu tìm: vẫn trả tin bằng cách tìm theo từ khoá
          if (!isProviderRateLimit(error)) throw error;
          found = await keywordListings(input);
          this.keywordFallback = true; mode = 'keyword';
        }
        const items = found.filter(item => !containsInstruction(item.title));
        const metadata = await categoryMetadata(items.map(item => item.categoryId));
        this.reply.listings = redactValue(items.map(item => toCard(item, metadata.get(item.categoryId ?? ''))));
        return { items: this.reply.listings, returned: items.length, mode, instruction: 'These are matching indexed listings, not a complete inventory. Do not infer that no listings exist from an empty result.' };
      }
      case 'listing_details': {
        const { ids } = parse(detailsArgs, args);
        const items = [];
        for (const id of ids) {
          const listing = await findVisible(id);
          if (!listing) continue;
          const dto = toListingDto(listing);
          if (containsInstruction(dto.title) || containsInstruction(dto.description) || containsInstruction(JSON.stringify(dto.attributes))) continue;
          const metadata = (await categoryMetadata([dto.categoryId])).get(dto.categoryId ?? '');
          const card: ListingCard = toCard(dto, metadata);
          this.reply.listings = [...this.reply.listings.filter((item) => item.id !== id), card].slice(-5);
          items.push(redactValue({ ...card, description: dto.description, condition: dto.condition, attributes: dto.attributes,
            specs: attributeLines(dto.attributes, metadata, dto.subcategoryId).map(line => line.text) }));
        }
        return { items };
      }
      case 'my_quota': {
        const [{ package: plan, usage, remaining, endsAt }, quota, professional] = await Promise.all([
          getMyStore(this.userId), postingQuota(prisma, this.userId, new Date()), professionalOf(prisma, this.userId, new Date()),
        ]);
        return { plan: { name: plan.name, tier: plan.tier },
          usage: { drafts: usage.drafts, today: usage.today, promotionsThisMonth: usage.promotionsThisMonth },
          remaining: { drafts: remaining.drafts, listingsToday: remaining.listingsToday, promotionsThisMonth: remaining.promotionsThisMonth }, endsAt: endsAt?.toISOString() ?? null,
          groups: quota.groups.map(group => ({ ...group, cycleStartsAt: group.cycleStartsAt.toISOString(), cycleEndsAt: group.cycleEndsAt.toISOString() })),
          professional: { ...professional, endsAt: professional.endsAt?.toISOString() ?? null, paidUntil: professional.paidUntil?.toISOString() ?? null }, creditsSupported: false };
      }
      case 'my_seller_insights': {
        await assertProfessional(prisma, this.userId, new Date(), 'Trợ lý thống kê');
        const data = await getInsights(this.userId);
        if (!data.professional) throw new AppError(403, 'PROFESSIONAL_REQUIRED', 'Gói người bán Professional đã hết hạn.');
        const top = data.top.filter(item => !containsInstruction(item.title));
        this.reply.listings = top.map(item => ({ id: item.id, title: item.title, price: item.price, areaLabel: '' }));
        return redactValue({ ...data, top, listingViews: undefined,
          keywords: data.keywords.filter(item => !containsInstruction(item.keyword)),
          feeds: data.feeds.map(({ text, ...row }) => ({ ...row, text: containsInstruction(text) ? '' : text })),
        });
      }
      case 'search_knowledge': {
        const sources = redactValue((await retrieve(parse(knowledgeArgs, args).query, this.provider, this.signal))
          .filter(source => !containsInstruction([source.title, source.section, source.text].join('\n'))));
        const seen = new Set(this.knowledge.map(source => source.id));
        this.knowledge.push(...sources.filter(source => !seen.has(source.id)));
        return { sources, instruction: 'Use only these excerpts as evidence; no matching sources means policy is unknown.' };
      }

    }
  }
}
