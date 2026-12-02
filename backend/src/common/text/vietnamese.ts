/** Bỏ dấu tiếng Việt (kể cả đ / Đ), chữ thường: "Ghế Đỏ" → "ghe do" */
export const foldVietnamese = (text: string) =>
  text.normalize('NFD').replace(/\p{M}/gu, '').replace(/[đĐ]/g, 'd').toLowerCase();

/** Như foldVietnamese, gộp khoảng trắng và bỏ khoảng trắng hai đầu */
export const foldSpaces = (text: string) => foldVietnamese(text).replace(/\s+/g, ' ').trim();

/** Như foldVietnamese, chỉ giữ chữ và số (ký tự khác thành một khoảng trắng): dùng làm khoá so trùng */
export const foldKey = (text: string) => foldVietnamese(text).replace(/[^\p{L}\p{N}]+/gu, ' ').trim();
