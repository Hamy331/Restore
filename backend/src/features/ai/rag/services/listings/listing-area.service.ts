import { foldKey } from '../../../../../common/text/vietnamese.js';
import { PROVINCES } from '../../../../catalog/index.js';

// Cách gọi quen thuộc không trùng tên đơn vị hành chính
const ALIASES: Record<string, string> = {
  hcm: '79', hcmc: '79', tphcm: '79', 'tp hcm': '79', 'sai gon': '79', saigon: '79', 'ho chi minh city': '79',
  hn: '01', hanoi: '01', danang: '48', haiphong: '31', cantho: '92',
};

const NAMES: [string, string][] = [
  ...PROVINCES.map((province): [string, string] => [foldKey(province.shortName ?? province.name), province.code]),
  ...Object.entries(ALIASES),
];

/**
 * Mã tỉnh/thành trong khu vực người dùng nói ("Ho Chi Minh City", "TP.HCM", "Sài Gòn", "Cầu Giấy, Hà Nội").
 * Không nhận ra tỉnh nào, hoặc nhắc tới hai tỉnh khác nhau, thì undefined: khi đó chỉ dùng khu vực để xếp hạng.
 */
export function provinceCodeOf(area?: string | null): string | undefined {
  if (!area) return undefined;
  const text = ` ${foldKey(area)} `;
  const codes = new Set(NAMES.filter(([name]) => text.includes(` ${name} `)).map(([, code]) => code));
  return codes.size === 1 ? [...codes][0] : undefined;
}

/** Tên ngắn của tỉnh/thành trong [area] ("Hồ Chí Minh"), để nói lại trong lời dẫn kết quả */
export function provinceNameOf(area?: string | null): string | undefined {
  const code = provinceCodeOf(area);
  const province = code ? PROVINCES.find((unit) => unit.code === code) : undefined;
  return province ? province.shortName ?? province.name : undefined;
}
