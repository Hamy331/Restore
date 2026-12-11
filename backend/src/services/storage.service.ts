import { mkdir, readFile, unlink, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { Readable } from 'node:stream';
import { v2 as cloudinary, type UploadApiOptions } from 'cloudinary';

/**
 * Lưu file người dùng tải lên. Hai driver, chọn bằng STORAGE_DRIVER:
 *  - disk (mặc định, máy dev / test): <STORAGE_DISK_ROOT | ./uploads>/<area>/<name>
 *  - cloudinary: asset <CLOUDINARY_ROOT_FOLDER | media>/<area>/<tên không đuôi>, cấu hình bằng CLOUDINARY_URL.
 *    Khu công khai (bảng tin, avatar, ảnh bìa, ảnh banner cũ) để kiểu "upload"; khu cần kiểm quyền để kiểu
 *    "authenticated" (URL phải có chữ ký do server tạo).
 *
 * Module nghiệp vụ chỉ gọi putObject / getObject / removeObject / deliveryUrl, không biết file nằm ở đâu.
 * Đọc ảnh: có deliveryUrl (Cloudinary) thì route chuyển hướng sang CDN, VPS không phải gửi byte ảnh;
 * không có (disk) thì route tự gửi file.
 */

/** Thư mục logic: listings = ảnh tin, admin = ảnh nội dung, feeds = ảnh bảng tin, avatars = ảnh đại diện,
 *  covers = ảnh bìa trang cá nhân, posters = ảnh poster Đối tác cũ, nay là banner trang chủ (chỉ đọc), shops = ảnh bìa cũ (chỉ đọc),
 *  verifications = giấy tờ hồ sơ Đối tác, chat = tệp trong chat, support = ảnh đính kèm yêu cầu hỗ trợ */
export type StorageArea = 'feed-videos' | 'listings' | 'admin' | 'feeds' | 'avatars' | 'covers' | 'posters' | 'shops' | 'verifications' | 'chat' | 'support';

export const STORAGE_DRIVERS = ['disk', 'cloudinary'] as const;
export type StorageDriver = (typeof STORAGE_DRIVERS)[number];

/** Khu ai cũng xem được: URL CDN không cần chữ ký */
const PUBLIC_AREAS: readonly StorageArea[] = ['feeds', 'avatars', 'covers', 'posters', 'shops'];

const CONTENT_TYPES: Record<string, string> = { '.mp4': 'video/mp4', '.mov': 'video/quicktime', '.webm': 'video/webm', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.png': 'image/png', '.webp': 'image/webp' };

/** Content-Type theo đuôi file */
export const contentTypeOf = (name: string) => CONTENT_TYPES[path.extname(name).toLowerCase()] ?? 'application/octet-stream';

/** Driver đang dùng; giá trị lạ thì báo lỗi (validateEnvironment gọi lúc khởi động) */
export function storageDriver(): StorageDriver {
  const value = (process.env.STORAGE_DRIVER?.trim() || 'disk') as StorageDriver;
  if (!STORAGE_DRIVERS.includes(value)) throw new Error(`STORAGE_DRIVER must be one of: ${STORAGE_DRIVERS.join(', ')}.`);
  return value;
}

/** Tên file chỉ gồm chữ, số, '.', '-', '_' (không cho thoát khỏi thư mục) */
function assertName(name: string) {
  if (!/^[A-Za-z0-9._-]+$/.test(name) || name.startsWith('.')) throw new Error(`Invalid storage object name: ${name}`);
}

/** Lỗi "đã có file", cùng mã EEXIST cho mọi driver */
const alreadyExists = (key: string) => Object.assign(new Error(`Storage object already exists: ${key}`), { code: 'EEXIST' });

/* ---------- Cỡ ảnh thu nhỏ ---------- */

/** Các cỡ ảnh thu nhỏ app xin qua `?w=` (frontend: media_url.dart) */
export const THUMB_WIDTHS = [240, 480, 960] as const;
export type ThumbWidth = (typeof THUMB_WIDTHS)[number];

/** `?w=` → cỡ nhỏ nhất đủ rộng; không gửi, sai hoặc lớn hơn 960 thì null (ảnh gốc) */
export function thumbWidth(value: unknown): ThumbWidth | null {
  const raw = Array.isArray(value) ? value[0] : value;
  if (typeof raw !== 'string' || !/^\d{1,5}$/.test(raw)) return null;
  const width = Number(raw);
  if (width <= 0) return null;
  return THUMB_WIDTHS.find((size) => size >= width) ?? null;
}

/* ---------- disk ---------- */

const diskPath = (area: StorageArea, name: string) =>
  path.join(process.env.STORAGE_DISK_ROOT?.trim() || path.join(process.cwd(), 'uploads'), area, name);

const disk = {
  async put(area: StorageArea, name: string, bytes: Buffer) {
    const file = diskPath(area, name);
    await mkdir(path.dirname(file), { recursive: true });
    await writeFile(file, bytes, { flag: 'wx' });
  },
  async get(area: StorageArea, name: string) {
    try {
      return await readFile(diskPath(area, name));
    } catch (error) {
      if ((error as NodeJS.ErrnoException).code === 'ENOENT') return null;
      throw error;
    }
  },
  async remove(area: StorageArea, name: string) {
    await unlink(diskPath(area, name)).catch((error: NodeJS.ErrnoException) => {
      if (error.code !== 'ENOENT') throw error;
    });
  },
  url: (): string | null => null,
};

/* ---------- Cloudinary ---------- */

let configuredFrom: string | null = null;

/** Cấu hình SDK từ CLOUDINARY_URL = cloudinary://<api_key>:<api_secret>@<cloud_name> */
function cloudinaryReady() {
  const raw = process.env.CLOUDINARY_URL?.trim();
  if (!raw) throw new Error('STORAGE_DRIVER=cloudinary needs CLOUDINARY_URL.');
  if (configuredFrom !== raw) {
    let url: URL;
    try {
      url = new URL(raw);
    } catch {
      throw new Error('CLOUDINARY_URL must look like cloudinary://<api_key>:<api_secret>@<cloud_name>.');
    }
    if (url.protocol !== 'cloudinary:' || !url.hostname || !url.username || !url.password) {
      throw new Error('CLOUDINARY_URL must look like cloudinary://<api_key>:<api_secret>@<cloud_name>.');
    }
    cloudinary.config({
      cloud_name: url.hostname, api_key: decodeURIComponent(url.username),
      api_secret: decodeURIComponent(url.password), secure: true, analytics: false,
    });
    configuredFrom = raw;
  }
  return cloudinary;
}

/** Vị trí asset của file <area>/<name> trên Cloudinary */
function asset(area: StorageArea, name: string) {
  const { name: base, ext } = path.parse(name);
  const root = process.env.CLOUDINARY_ROOT_FOLDER?.trim() || 'media';
  return {
    publicId: `${root}/${area}/${base}`,
    folder: `${root}/${area}`,
    format: ext.slice(1).toLowerCase(),
    resourceType: contentTypeOf(name).startsWith('video/') ? 'video' as const : 'image' as const,
    type: PUBLIC_AREAS.includes(area) ? 'upload' as const : 'authenticated' as const,
  };
}

/** Ảnh lưu tối đa 2000px cạnh dài; Cloudinary mã hoá lại nên bỏ luôn EXIF / GPS của ảnh gốc */
const IMAGE_INCOMING = [{ width: 2000, height: 2000, crop: 'limit' }];

/** Khu video được nén: giữ bản gốc, thêm bản xem MP4 ≤720px (chất lượng / codec tự chọn) và ảnh bìa */
const COMPRESSED_VIDEO_AREAS: readonly StorageArea[] = ['feed-videos'];
const VIDEO_VIEW = { width: 720, crop: 'limit', quality: 'auto', video_codec: 'auto' };
/** Ảnh bìa: JPG ≤720px, Cloudinary tự chọn khung hình rõ nét (khung đầu hay là màn đen khi video mở dần) */
const VIDEO_POSTER = { width: 720, crop: 'limit', start_offset: 'auto' };
/**
 * Cloudinary tạo sẵn bản xem và ảnh bìa ngay sau khi tải lên, chạy nền (không bắt người đăng chờ). Phải trùng
 * đúng biến đổi của URL xem để CDN dùng lại file đã tạo, không nén lại mỗi lần
 */
const VIDEO_EAGER = [{ ...VIDEO_VIEW, format: 'mp4' }, { ...VIDEO_POSTER, format: 'jpg' }];

const cloud = {
  async put(area: StorageArea, name: string, bytes: Buffer) {
    const a = asset(area, name);
    const options: UploadApiOptions = {
      public_id: a.publicId, asset_folder: a.folder, resource_type: a.resourceType, type: a.type,
      overwrite: false, unique_filename: false, use_filename: false,
      ...(a.resourceType === 'image' ? { transformation: IMAGE_INCOMING } : {}),
      ...(a.resourceType === 'video' && COMPRESSED_VIDEO_AREAS.includes(area) ? { eager: VIDEO_EAGER, eager_async: true } : {}),
    };
    const result = await new Promise<Record<string, unknown>>((resolve, reject) => {
      const upload = cloudinaryReady().uploader.upload_stream(options, (error, response) =>
        error || !response ? reject(error ?? new Error('Cloudinary upload failed')) : resolve(response as Record<string, unknown>));
      Readable.from(bytes).pipe(upload);
    });
    if (result.existing === true) throw alreadyExists(`${area}/${name}`);
  },
  async get(area: StorageArea, name: string) {
    const response = await fetch(cloud.originalUrl(area, name));
    if (response.status === 404) return null;
    if (!response.ok) throw new Error(`Cloudinary download ${area}/${name} failed: ${response.status}`);
    return Buffer.from(await response.arrayBuffer());
  },
  async remove(area: StorageArea, name: string) {
    const a = asset(area, name);
    const result = await cloudinaryReady().uploader.destroy(a.publicId, {
      resource_type: a.resourceType, type: a.type, invalidate: true,
    }) as { result?: string };
    if (result.result !== 'ok' && result.result !== 'not found') {
      throw new Error(`Cloudinary delete ${area}/${name} failed: ${result.result}`);
    }
  },
  originalUrl: (area: StorageArea, name: string) => cloud.url(area, name, null),
  /** URL CDN; có [width] thì là bản thu nhỏ (định dạng / chất lượng tự chọn theo trình duyệt) */
  url(area: StorageArea, name: string, width: ThumbWidth | null) {
    const a = asset(area, name);
    return cloudinaryReady().url(a.publicId, {
      resource_type: a.resourceType, type: a.type, format: a.format, sign_url: a.type === 'authenticated', secure: true,
      ...(width && a.resourceType === 'image'
        ? { transformation: [{ width, crop: 'limit', fetch_format: 'auto', quality: 'auto' }] }
        : {}),
    });
  },
  /** URL bản xem đã nén và ảnh bìa của video */
  videoUrls(area: StorageArea, name: string) {
    const a = asset(area, name);
    const signed = (format: string, transformation: object) => cloudinaryReady().url(a.publicId, {
      resource_type: 'video', type: a.type, format, sign_url: a.type === 'authenticated', secure: true, transformation: [transformation],
    });
    return { view: signed('mp4', VIDEO_VIEW), poster: signed('jpg', VIDEO_POSTER) };
  },
};

/* ---------- API dùng chung ---------- */

const driver = () => (storageDriver() === 'cloudinary' ? cloud : disk);

/** Lưu file mới; trùng tên thì lỗi code EEXIST (tên luôn là UUID nên thực tế không xảy ra) */
export function putObject(area: StorageArea, name: string, bytes: Buffer): Promise<void> {
  assertName(name);
  return driver().put(area, name, bytes);
}

/** Đọc file; null nếu không có */
export function getObject(area: StorageArea, name: string): Promise<Buffer | null> {
  assertName(name);
  return driver().get(area, name);
}

/** Xóa file; không có thì bỏ qua */
export function removeObject(area: StorageArea, name: string) {
  assertName(name);
  return driver().remove(area, name);
}

/**
 * URL CDN để chuyển hướng tới (đã kiểm quyền xong), [width] là cỡ thu nhỏ; null khi driver không có CDN (disk).
 * Khu "authenticated" có chữ ký nên không tự đổi được cỡ / định dạng.
 */
export function deliveryUrl(area: StorageArea, name: string, width: ThumbWidth | null = null): string | null {
  assertName(name);
  return driver().url(area, name, width);
}

/**
 * Video nén (Cloudinary, khu video Feeds): URL bản xem MP4 ≤720px và ảnh bìa JPG (khung hình tự chọn).
 * null khi không nén: driver disk, khu khác hoặc không phải video. Bản gốc vẫn ở deliveryUrl.
 */
export function compressedVideoUrls(area: StorageArea, name: string): { view: string; poster: string } | null {
  assertName(name);
  if (storageDriver() !== 'cloudinary' || !COMPRESSED_VIDEO_AREAS.includes(area) || !contentTypeOf(name).startsWith('video/')) return null;
  return cloud.videoUrls(area, name);
}

/** Giấy phép tải video thẳng lên CDN: app gửi file kèm [fields] tới [uploadUrl] (multipart, trường file) */
export type DirectUpload = { uploadUrl: string; fields: Record<string, string> };

/**
 * Giấy phép (có chữ ký, hạn 1 giờ) để app tải video <area>/<name> thẳng lên Cloudinary, không qua server.
 * Chữ ký chốt tên, thư mục, kiểu riêng tư và bản nén nên app không đổi được. null khi driver disk.
 */
export function directVideoUpload(area: StorageArea, name: string, now = new Date()): DirectUpload | null {
  assertName(name);
  if (storageDriver() !== 'cloudinary') return null;
  const a = asset(area, name);
  if (a.resourceType !== 'video') throw new Error(`Not a video: ${area}/${name}`);
  const sdk = cloudinaryReady();
  const params: Record<string, string> = {
    public_id: a.publicId, asset_folder: a.folder, type: a.type, overwrite: 'false',
    timestamp: String(Math.floor(now.getTime() / 1000)),
    ...(COMPRESSED_VIDEO_AREAS.includes(area) ? { eager: (sdk.utils as unknown as { build_eager(eager: object[]): string }).build_eager(VIDEO_EAGER), eager_async: 'true' } : {}),
  };
  const { api_key: apiKey, api_secret: apiSecret } = sdk.config();
  return {
    uploadUrl: sdk.utils.api_url('upload', { resource_type: 'video' }),
    fields: { ...params, api_key: apiKey!, signature: sdk.utils.api_sign_request(params, apiSecret!) },
  };
}

/** Thông tin video đã lưu trên CDN (sau khi app tải thẳng lên); null nếu chưa có / driver disk */
export async function storedVideoInfo(area: StorageArea, name: string): Promise<{ bytes: number; durationSeconds: number | null; format: string } | null> {
  assertName(name);
  if (storageDriver() !== 'cloudinary') return null;
  const a = asset(area, name);
  try {
    // Thiếu media_metadata thì Cloudinary không trả thời lượng video
    const resource = await cloudinaryReady().api.resource(a.publicId, { resource_type: 'video', type: a.type, media_metadata: true }) as
      { bytes?: number; duration?: number; format?: string };
    return { bytes: Number(resource.bytes ?? 0), durationSeconds: typeof resource.duration === 'number' ? resource.duration : null, format: String(resource.format ?? '') };
  } catch (error) {
    if ((error as { error?: { http_code?: number } }).error?.http_code === 404) return null;
    throw error;
  }
}

/**
 * Tên file video trong <area> tải lên CDN trong khoảng [from, to) (mới nhất trước, tối đa [max]); [] khi driver disk.
 * Dùng để dọn video app đã tải thẳng lên nhưng không xác nhận.
 */
export async function recentVideoNames(area: StorageArea, from: Date, to: Date, max = 500): Promise<string[]> {
  if (storageDriver() !== 'cloudinary') return [];
  const folder = asset(area, 'x.mp4').folder;
  const result = await cloudinaryReady().search
    .expression(`asset_folder="${folder}" AND resource_type:video AND uploaded_at>"${from.toISOString()}" AND uploaded_at<"${to.toISOString()}"`)
    .sort_by('uploaded_at', 'desc').max_results(max).execute() as { resources: { public_id: string; format: string }[] };
  return result.resources.map((resource) => `${resource.public_id.slice(folder.length + 1)}.${resource.format}`);
}

/** Kiểm tra cấu hình lúc khởi động */
export function validateStorageEnvironment(current: StorageDriver = storageDriver()) {
  if (current === 'cloudinary') cloudinaryReady();
}

/** File đọc để trả cho app: URL CDN để chuyển hướng tới, hoặc byte file (driver disk) */
export type StoredFile = { url: string } | { bytes: Buffer; contentType: string };

/** Đọc file để trả cho app (đã kiểm quyền xong); null nếu không có */
export async function readStored(area: StorageArea, name: string, width: ThumbWidth | null = null): Promise<StoredFile | null> {
  const url = deliveryUrl(area, name, width);
  if (url) return { url };
  const bytes = await getObject(area, name);
  return bytes ? { bytes, contentType: contentTypeOf(name) } : null;
}
