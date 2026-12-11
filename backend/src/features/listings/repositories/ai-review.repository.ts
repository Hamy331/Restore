import { prisma } from '../../../lib/prisma.js';

/** Tin / bản sửa chờ duyệt cần AI xem; hash = md5 nội dung lúc đọc */
export type PendingReview = { id: string; kind: 'LISTING' | 'REVISION'; title: string; description: string; images: string[]; category: string | null;
  hash: string; ownerId: string; categoryId: string | null; price: { toString(): string }; flagged: boolean;
  version: Date };

/**
 * [batch] tin / bản sửa chờ duyệt chưa có kết quả AI (hoặc đã đổi nội dung), gửi sớm trước.
 * Công thức hash phải khớp contentHash trong ai-review.service.
 */
export const findPendingReviews = (batch: number) =>
  prisma.$queryRaw<PendingReview[]>`
    SELECT id, kind, title, description, images, category, hash, "ownerId", "categoryId", price, flagged, version FROM (
      SELECT l.id, 'LISTING' AS kind, l.title, l.description, l.images, c.name AS category, l."updatedAt" AS since,
        md5(l.title || chr(10) || l.description || chr(10) || array_to_string(l.images, ' ')) AS hash, l."aiReview" AS review,
        l."ownerId", l."categoryId", l.price, l.flagged, l."updatedAt" AS version
      FROM "Listing" l LEFT JOIN "Category" c ON c.id = l."categoryId"
      WHERE l.status = 'PENDING'
      UNION ALL
      SELECT r."listingId", 'REVISION', r.title, r.description, r.images, c.name, r."submittedAt",
        md5(r.title || chr(10) || r.description || chr(10) || array_to_string(r.images, ' ')), r."aiReview",
        l."ownerId", l."categoryId", r.price, r.flagged, r."updatedAt"
      FROM "ListingRevision" r JOIN "Listing" l ON l.id = r."listingId" LEFT JOIN "Category" c ON c.id = l."categoryId"
      WHERE r.status = 'PENDING'
    ) pending
    WHERE review IS NULL OR review->>'hash' IS DISTINCT FROM hash
    ORDER BY since LIMIT ${batch}`;

/*
 * Lưu kết quả AI bằng SQL thô để không đổi updatedAt: admin dùng updatedAt để biết tin có bị sửa từ lúc mở không
 */
export const saveListingReview = (id: string, review: unknown) =>
  prisma.$executeRaw`UPDATE "Listing" SET "aiReview" = ${JSON.stringify(review)}::jsonb WHERE id = ${id}`;

export const saveRevisionReview = (listingId: string, review: unknown) =>
  prisma.$executeRaw`UPDATE "ListingRevision" SET "aiReview" = ${JSON.stringify(review)}::jsonb WHERE "listingId" = ${listingId}`;
