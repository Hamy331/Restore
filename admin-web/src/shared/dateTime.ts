/** Ngày giờ kiểu Việt Nam, chưa có thì gạch ngang */
export const dateTime = (value: string | null) => (value ? new Date(value).toLocaleString('vi-VN') : '—');
