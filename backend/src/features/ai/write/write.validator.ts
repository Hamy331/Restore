import { z } from 'zod';
import { SOURCES, type ComposeField } from './write.type.js';

/** Schema Gemini (responseJsonSchema) tạo theo danh mục: select dùng enum các option value */
export function composeSchema(fields: ComposeField[]) {
  const attributes = Object.fromEntries(fields.map((field) => [field.key, {
    type: 'object',
    properties: {
      value: field.type === 'select' ? { type: 'string', enum: field.options.map((option) => option.value) } : { type: 'string', maxLength: field.maxLength },
      from: { type: 'string', enum: SOURCES },
    },
    required: ['value', 'from'],
  }]));
  const properties: Record<string, object> = {
    categoryMatch: { type: 'boolean' },
    title: { type: 'string' },
    description: { type: 'string' },
    ...(fields.length && { attributes: { type: 'object', properties: attributes } }),
    prohibited: { type: 'boolean' },
    reason: { type: 'string' },
  };
  return { type: 'object', properties, required: Object.keys(properties) };
}

/** Danh sách trường cho AI đọc: "key | tên | kiểu | giá trị được phép" */

export const writeAnswer = z.object({
  categoryMatch: z.boolean(), title: z.string(), description: z.string(),
  attributes: z.record(z.string(), z.unknown()).optional(), prohibited: z.boolean(), reason: z.string(),
});
