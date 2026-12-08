import type { ApiClient } from './api-client.js';
/** Ảnh PNG 1×1 hợp lệ để thử upload */
export const PNG = Buffer.from(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg==',
  'base64',
);

/** Body hợp lệ để tạo tin trong danh mục "other" (không có thuộc tính bắt buộc) */
export const listingBody = (title = 'Tin tạo qua API thử') => ({
  title,
  description: 'Mô tả đủ dài cho tin đăng thử nghiệm.',
  price: '250000',
  condition: 'USED_GOOD',
  categoryId: 'other',
  location: { provinceCode: '79', wardCode: '26740', streetAddress: '1 Đường Thử' },
});

/**
 * Admin duyệt / từ chối tin [id] đang chờ (tin mới hoặc bản sửa của tin đã duyệt) qua /admin/listings,
 * lấy updatedAt trong hàng chờ như trang admin. Trả về phản hồi của POST /admin/listings/:id/decision.
 */
export async function decideListing(api: ApiClient, token: string, id: string, action: 'APPROVE' | 'REJECT', reason = '') {
  const updatedAt = await pendingVersion(api, token, id);
  return api.post(`/admin/listings/${id}/decision`, { token, body: { action, reason, updatedAt } });
}

/** updatedAt của tin [id] trong hàng chờ admin (của bản sửa nếu là bản sửa chờ duyệt) */
export async function pendingVersion(api: ApiClient, token: string, id: string): Promise<string> {
  for (const query of ['status=PENDING', 'edit=PENDING']) {
    const res = await api.get(`/admin/listings?${query}`, { token });
    const item = res.body.data.items.find((row: { id: string }) => row.id === id);
    if (item) return item.pendingEdit?.updatedAt ?? item.updatedAt;
  }
  throw new Error(`không thấy ${id} trong hàng chờ duyệt`);
}
