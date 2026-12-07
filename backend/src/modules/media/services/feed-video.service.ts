import { randomUUID } from 'node:crypto';
import { execFile } from 'node:child_process';
import { mkdtemp, writeFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { promisify } from 'node:util';
import ffprobe from '@ffprobe-installer/ffprobe';
import type { Prisma } from '@prisma/client';
import { prisma } from '../../../lib/prisma.js';
import { AppError } from '../../../common/errors/app-error.js';
import {
  compressedVideoUrls, deliveryUrl, directVideoUpload, putObject, readStored, recentVideoNames, removeObject, storedVideoInfo,
  type StoredFile,
} from '../../../services/storage.service.js';

export const VIDEO_MAX_BYTES = 100 * 1024 * 1024;
export const VIDEO_MAX_SECONDS = 60;
export const VIDEO_AREA = 'feed-videos';
const PREFIX = `/api/v1/media/${VIDEO_AREA}/`;
const NAME = /^[A-Za-z0-9-]{1,64}_[0-9a-f-]{36}\.(mp4|mov|webm)$/;
const execute = promisify(execFile);
type VideoInfo = {
  format?: { duration?: string; format_name?: string };
  streams?: { codec_type?: string; duration?: string; nb_read_packets?: string; disposition?: { attached_pic?: number } }[];
  packets?: { pts_time?: string; dts_time?: string; duration_time?: string; flags?: string }[];
};

/** Đọc container và các luồng, không tin thời lượng hoặc đuôi file do client gửi. */
export function checkedVideoInfo(info: VideoInfo) {
  const video = info.streams?.filter(s => s.codec_type === 'video' && !s.disposition?.attached_pic) ?? [];
  const durations = [Number(info.format?.duration), ...(info.streams ?? []).map(s => Number(s.duration)).filter(Number.isFinite)];
  const durationSeconds = Math.max(...durations);
  if (video.length !== 1 || !(Number(video[0]?.nb_read_packets) > 0) || !Number.isFinite(durationSeconds) || durationSeconds <= 0) {
    throw new AppError(415, 'INVALID_VIDEO', 'Chọn một video MP4, MOV hoặc WebM hợp lệ.');
  }
  if (durationSeconds > VIDEO_MAX_SECONDS) throw new AppError(400, 'VIDEO_TOO_LONG', 'Video tối đa 60 giây.');
  let first = Infinity, last = -Infinity;
  for (const packet of info.packets ?? []) {
    // Bỏ gói được đánh dấu không phát (VD phần đệm đầu của âm thanh).
    if (packet.flags?.includes('D')) continue;
    const timestamp = Number(packet.pts_time ?? packet.dts_time);
    if (!Number.isFinite(timestamp)) continue;
    const duration = Number(packet.duration_time);
    first = Math.min(first, timestamp);
    last = Math.max(last, timestamp + (Number.isFinite(duration) && duration > 0 ? duration : 0));
  }
  if (!Number.isFinite(first) || !Number.isFinite(last)) {
    throw new AppError(415, 'INVALID_VIDEO', 'Không xác định được thời lượng video.');
  }
  // Chỉ bù sai số số thực ở mức micro giây, không nới giới hạn thời lượng.
  if (last - Math.max(0, first) > VIDEO_MAX_SECONDS + 0.000001) {
    throw new AppError(400, 'VIDEO_TOO_LONG', 'Video tối đa 60 giây.');
  }
  const format = info.format?.format_name ?? '';
  const extension = format.includes('webm') || format.includes('matroska') ? 'webm' : format.includes('mov') || format.includes('mp4') ? 'mp4' : null;
  if (!extension) throw new AppError(415, 'INVALID_VIDEO', 'Chọn video MP4, MOV hoặc WebM.');
  return { durationSeconds, extension };
}

export async function inspectVideo(bytes: unknown) {
  if (!Buffer.isBuffer(bytes) || !bytes.length) throw new AppError(415, 'INVALID_VIDEO', 'Chọn video hợp lệ.');
  if (bytes.length > VIDEO_MAX_BYTES) throw new AppError(413, 'VIDEO_TOO_LARGE', 'Video tối đa 100 MB.');
  const mp4 = bytes.toString('ascii', 4, 8) === 'ftyp';
  const webm = bytes.subarray(0, 4).equals(Buffer.from([0x1a, 0x45, 0xdf, 0xa3]));
  if (!mp4 && !webm) throw new AppError(415, 'INVALID_VIDEO', 'Chọn video MP4, MOV hoặc WebM.');
  const directory = await mkdtemp(path.join(tmpdir(), 'feed-video-'));
  try {
    const file = path.join(directory, 'upload');
    await writeFile(file, bytes, { flag: 'wx' });
    const result = await execute(ffprobe.path, [
      '-v', 'error', '-protocol_whitelist', 'file', '-format_whitelist', 'mov,matroska,webm',
      '-count_packets', '-show_packets', '-show_entries', 'format=duration,format_name:stream=codec_type,duration,nb_read_packets:stream_disposition=attached_pic:packet=pts_time,dts_time,duration_time,flags',
      '-of', 'json', file,
    ], { windowsHide: true, timeout: 20_000, maxBuffer: 16 * 1024 * 1024 });
    return checkedVideoInfo(JSON.parse(result.stdout));
  } catch (error) {
    if (error instanceof AppError) throw error;
    throw new AppError(415, 'INVALID_VIDEO', 'Không đọc được video. Chọn file MP4, MOV hoặc WebM hợp lệ.');
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
}

/** Video bài Bảng tin (mọi tài khoản đăng bài được): MP4 / MOV / WebM, tối đa 60 giây, 100 MB */
export async function uploadFeedVideo(userId: string, bytes: unknown) {
  const info = await inspectVideo(bytes);
  const name = `${userId}_${randomUUID()}.${info.extension}`;
  if (!NAME.test(name)) throw new AppError(400, 'INVALID_USER', 'Tài khoản không hợp lệ.');
  const url = `${PREFIX}${name}`;
  await putObject(VIDEO_AREA, name, bytes as Buffer);
  try {
    await prisma.feedVideoUpload.create({ data: { url, ownerId: userId, bytes: (bytes as Buffer).length, durationSeconds: info.durationSeconds } });
  } catch (error) {
    await removeObject(VIDEO_AREA, name);
    throw error;
  }
  return { videoUrl: url, durationSeconds: info.durationSeconds, bytes: (bytes as Buffer).length };
}

const EXTENSIONS = ['mp4', 'mov', 'webm'] as const;

/**
 * Bước 1 của tải thẳng (Cloudinary): giấy phép để app gửi video thẳng lên CDN, không qua server.
 * [extension]: đuôi file app chọn (mp4 | mov | webm). Driver disk thì 409 DIRECT_UPLOAD_UNAVAILABLE: app gửi qua
 * POST /media/videos như cũ.
 */
export function createVideoUploadTicket(userId: string, extension: unknown, now = new Date()) {
  const ext = typeof extension === 'string' ? extension.trim().toLowerCase().replace(/^\./, '') : '';
  if (!(EXTENSIONS as readonly string[]).includes(ext)) throw new AppError(415, 'INVALID_VIDEO', 'Chọn video MP4, MOV hoặc WebM.');
  const name = `${userId}_${randomUUID()}.${ext}`;
  if (!NAME.test(name)) throw new AppError(400, 'INVALID_USER', 'Tài khoản không hợp lệ.');
  const upload = directVideoUpload(VIDEO_AREA, name, now);
  if (!upload) throw new AppError(409, 'DIRECT_UPLOAD_UNAVAILABLE', 'Máy chủ nhận video qua POST /media/videos.');
  return { videoUrl: `${PREFIX}${name}`, ...upload, maxBytes: VIDEO_MAX_BYTES, maxSeconds: VIDEO_MAX_SECONDS };
}

/** Video tải thẳng lên phải ra đúng giới hạn; không thì mã lỗi + câu báo (như khi gửi qua server) */
function directUploadProblem(info: { bytes: number; durationSeconds: number | null; format: string }) {
  if (!(EXTENSIONS as readonly string[]).includes(info.format)) return new AppError(415, 'INVALID_VIDEO', 'Chọn video MP4, MOV hoặc WebM hợp lệ.');
  if (info.bytes > VIDEO_MAX_BYTES) return new AppError(413, 'VIDEO_TOO_LARGE', 'Video tối đa 100 MB.');
  if (!info.durationSeconds || info.durationSeconds <= 0) return new AppError(415, 'INVALID_VIDEO', 'Không xác định được thời lượng video.');
  // CDN đo thời lượng lẻ vài phần trăm giây: làm tròn 0,1 giây để video đúng 60 giây không bị từ chối
  if (Math.round(info.durationSeconds * 10) / 10 > VIDEO_MAX_SECONDS) return new AppError(400, 'VIDEO_TOO_LONG', 'Video tối đa 60 giây.');
  return null;
}

/**
 * Bước 2 của tải thẳng: app báo đã gửi xong [videoUrl]. Server hỏi CDN thời lượng, dung lượng, định dạng;
 * sai giới hạn thì xoá file trên CDN và báo lỗi, đúng thì ghi nhận để đăng bài như video gửi qua server.
 * Đuôi file trên máy có thể sai (MOV thật ra là MP4...): videoUrl trả về theo định dạng CDN đo được, app dùng
 * link này để đăng bài. Gọi lại với video đã xác nhận thì trả kết quả cũ.
 */
export async function confirmVideoUpload(userId: string, videoUrl: unknown) {
  if (!isFeedVideoUrl(videoUrl) || !videoUrl.slice(PREFIX.length).startsWith(`${userId}_`)) {
    throw new AppError(400, 'INVALID_VIDEO', 'Video cần được tải lên từ tài khoản của bạn.');
  }
  const name = videoUrl.slice(PREFIX.length);
  const base = name.slice(0, -path.extname(name).length);
  const known = await prisma.feedVideoUpload.findFirst({ where: { url: { in: EXTENSIONS.map((ext) => `${PREFIX}${base}.${ext}`) } } });
  if (known) return { videoUrl: known.url, durationSeconds: known.durationSeconds, bytes: known.bytes };
  const info = await storedVideoInfo(VIDEO_AREA, name);
  if (!info) throw new AppError(409, 'VIDEO_NOT_UPLOADED', 'Chưa nhận được video, hãy tải lại.');
  const problem = directUploadProblem(info);
  if (problem) {
    await removeObject(VIDEO_AREA, name);
    throw problem;
  }
  const url = `${PREFIX}${base}.${info.format}`;
  const durationSeconds = info.durationSeconds!;
  await prisma.feedVideoUpload.upsert({
    where: { url }, update: {}, create: { url, ownerId: userId, bytes: info.bytes, durationSeconds },
  });
  return { videoUrl: url, durationSeconds, bytes: info.bytes };
}

/** App có 1 giờ (hạn giấy phép) để tải và xác nhận; quá 2 giờ chưa xác nhận thì coi là bỏ dở */
const UNCONFIRMED_AFTER_MS = 2 * 60 * 60_000;
/** Chỉ xét video tải lên trong 2 ngày gần nhất (job chạy mỗi giờ nên không sót) */
const UNCONFIRMED_LOOKBACK_MS = 2 * 24 * 60 * 60_000;

/** Xoá video app đã tải thẳng lên CDN mà không xác nhận (tắt app giữa chừng, video sai giới hạn...); trả số file đã xoá */
export async function removeUnconfirmedVideos(now = new Date()) {
  const names = await recentVideoNames(VIDEO_AREA, new Date(now.getTime() - UNCONFIRMED_LOOKBACK_MS), new Date(now.getTime() - UNCONFIRMED_AFTER_MS));
  if (!names.length) return 0;
  const known = new Set((await prisma.feedVideoUpload.findMany({
    where: { url: { in: names.map((name) => `${PREFIX}${name}`) } }, select: { url: true },
  })).map((row) => row.url));
  let removed = 0;
  for (const name of names) {
    if (known.has(`${PREFIX}${name}`) || !NAME.test(name)) continue;
    await removeObject(VIDEO_AREA, name);
    removed++;
  }
  return removed;
}

export const isFeedVideoUrl = (url: unknown): url is string =>
  typeof url === 'string' && url.startsWith(PREFIX) && NAME.test(url.slice(PREFIX.length));

/** Chỉ gắn file đã được backend kiểm tra và do chính người đăng bài tải lên. */
export async function assertFeedVideo(db: Prisma.TransactionClient, userId: string, url: string | null | undefined) {
  if (!url) return;
  const upload = await db.feedVideoUpload.findUnique({ where: { url } });
  if (!isFeedVideoUrl(url) || !upload || upload.ownerId !== userId || upload.bytes > VIDEO_MAX_BYTES || upload.durationSeconds > VIDEO_MAX_SECONDS) {
    throw new AppError(400, 'INVALID_VIDEO', 'Video cần được tải lên từ tài khoản của bạn.');
  }
}

const notFound = () => new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy video.');

/** Video đã có bản nén (chỉ nhớ khi đã có; chưa có thì lần sau kiểm lại) */
const compressedReady = new Set<string>();
const READY_CACHE_MAX = 20_000;
const READY_CHECK_TIMEOUT_MS = 3000;

/** Bản nén đã tạo xong chưa (Cloudinary nén nền sau khi tải lên, video dài có thể mất cả phút) */
async function isCompressedReady(name: string, url: string) {
  if (compressedReady.has(name)) return true;
  const ready = await fetch(url, { method: 'HEAD', signal: AbortSignal.timeout(READY_CHECK_TIMEOUT_MS) })
    .then((response) => response.ok, () => false);
  if (ready) {
    if (compressedReady.size >= READY_CACHE_MAX) compressedReady.clear();
    compressedReady.add(name);
  }
  return ready;
}

/** Chỉ cho test: quên các video đã biết có bản nén */
export const resetCompressedReadyCache = () => compressedReady.clear();

/**
 * Video để phát. Cloudinary: bản nén MP4 ≤720p; bản nén chưa xong (mới đăng) hoặc lỗi thì dùng tạm bản gốc,
 * final = false để không cache lâu. Disk: byte file gốc.
 */
export async function readFeedVideo(name: string): Promise<{ file: StoredFile; final: boolean }> {
  if (!NAME.test(name)) throw notFound();
  const compressed = compressedVideoUrls(VIDEO_AREA, name);
  if (compressed) {
    if (await isCompressedReady(name, compressed.view)) return { file: { url: compressed.view }, final: true };
    return { file: { url: deliveryUrl(VIDEO_AREA, name)! }, final: false };
  }
  const file = await readStored(VIDEO_AREA, name);
  if (!file) throw notFound();
  return { file, final: true };
}

/** Ảnh bìa (khung hình Cloudinary tự chọn) của video; null khi driver không tạo được (disk) */
export function readFeedVideoPoster(name: string): string | null {
  if (!NAME.test(name)) throw notFound();
  return compressedVideoUrls(VIDEO_AREA, name)?.poster ?? null;
}

/** Đường dẫn ảnh bìa trả cho app cùng video bài viết; null khi không có (disk: app tự lấy khung hình đầu) */
export function feedVideoPosterUrl(url: string): string | null {
  if (!isFeedVideoUrl(url)) return null;
  return compressedVideoUrls(VIDEO_AREA, url.slice(PREFIX.length)) ? `${url}/poster` : null;
}
