import { AppError } from '../../common/errors/app-error.js';
import { findProvince, findWard } from '../catalog/index.js';

/**
 * Địa chỉ trong hồ sơ (Chỉnh sửa hồ sơ > Thông tin riêng tư): tỉnh/thành, phường/xã
 * theo danh mục hành chính mới (2 cấp) và số nhà, đường. Chỉ chủ tài khoản xem / sửa.
 */
export const profileAddressSelect = {
  addressProvinceCode: true, addressWardCode: true, addressStreet: true,
} as const;

type AddressRow = { addressProvinceCode: string | null; addressWardCode: string | null; addressStreet: string | null };

const MAX_STREET = 200;

/** Địa chỉ trả cho app (kèm tên tỉnh, phường); null khi chưa có */
export function toProfileAddress(row: AddressRow) {
  if (!row.addressProvinceCode || !row.addressWardCode) return null;
  const province = findProvince(row.addressProvinceCode);
  const ward = findWard(row.addressWardCode);
  return {
    provinceCode: row.addressProvinceCode,
    provinceName: province?.name ?? null,
    wardCode: row.addressWardCode,
    wardName: ward?.name ?? null,
    streetAddress: row.addressStreet ?? '',
  };
}

const invalid = (message: string, field = 'address') => new AppError(422, 'INVALID_ADDRESS', message, field);

/** Body `address` của PATCH /users/me: null để xoá, hoặc { provinceCode, wardCode, streetAddress? } */
export function parseProfileAddress(value: unknown) {
  if (value === null) return { addressProvinceCode: null, addressWardCode: null, addressStreet: null };
  if (!value || typeof value !== 'object' || Array.isArray(value)) throw invalid('Địa chỉ không hợp lệ.');
  const { provinceCode, wardCode, streetAddress } = value as Record<string, unknown>;
  const province = findProvince(provinceCode);
  if (!province) throw invalid('Vui lòng chọn tỉnh, thành phố.', 'address.provinceCode');
  const ward = findWard(wardCode);
  if (!ward || ward.parentCode !== province.code) {
    throw invalid('Vui lòng chọn phường, xã thuộc tỉnh, thành phố đã chọn.', 'address.wardCode');
  }
  if (streetAddress != null && typeof streetAddress !== 'string') throw invalid('Địa chỉ cụ thể không hợp lệ.', 'address.streetAddress');
  const street = (streetAddress ?? '').replace(/\s+/g, ' ').trim();
  if (street.length > MAX_STREET) throw invalid(`Địa chỉ cụ thể tối đa ${MAX_STREET} ký tự.`, 'address.streetAddress');
  return { addressProvinceCode: province.code, addressWardCode: ward.code, addressStreet: street || null };
}
