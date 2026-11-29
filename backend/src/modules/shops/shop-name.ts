/** Bỏ trống tên cửa hàng thì dùng tên hiển thị của chủ shop. */
export const shopDisplayName = (name: string, ownerName: string) => name.trim() || ownerName;
