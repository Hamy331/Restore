import type { ListingCondition } from '@prisma/client';

export type ListingInspection = {
  title: string; description: string; condition: ListingCondition | null; prohibited: boolean;
  /** Ảnh rõ ràng là món khác tiêu đề, hoặc món rõ ràng không thuộc danh mục */
  mismatch: boolean; reason: string;
};
