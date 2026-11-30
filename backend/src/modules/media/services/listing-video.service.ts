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
import { assertProfessional } from '../../commerce/services/professional.service.js';
import { putObject, readStored, removeObject } from '../../../services/storage.service.js';

export const VIDEO_MAX_BYTES = 100 * 1024 * 1024;
export const VIDEO_MAX_SECONDS = 60;
export const VIDEO_AREA = 'listing-videos';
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
  const directory = await mkdtemp(path.join(tmpdir(), 'listing-video-'));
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

export async function uploadListingVideo(userId: string, bytes: unknown) {
  await assertProfessional(prisma, userId, new Date(), 'Video');
  const info = await inspectVideo(bytes);
  const name = `${userId}_${randomUUID()}.${info.extension}`;
  if (!NAME.test(name)) throw new AppError(400, 'INVALID_USER', 'Tài khoản không hợp lệ.');
  const url = `${PREFIX}${name}`;
  await putObject(VIDEO_AREA, name, bytes as Buffer);
  try {
    await prisma.listingVideoUpload.create({ data: { url, ownerId: userId, bytes: (bytes as Buffer).length, durationSeconds: info.durationSeconds } });
  } catch (error) {
    await removeObject(VIDEO_AREA, name);
    throw error;
  }
  return { videoUrl: url, durationSeconds: info.durationSeconds, bytes: (bytes as Buffer).length };
}

export const isListingVideoUrl = (url: unknown): url is string =>
  typeof url === 'string' && url.startsWith(PREFIX) && NAME.test(url.slice(PREFIX.length));

/** Chỉ gắn file đã được backend kiểm tra và do chính chủ tin tải lên. */
export async function assertListingVideo(db: Prisma.TransactionClient, userId: string, url: string | null | undefined, current?: string | null) {
  if (!url || url === current) return;
  await assertProfessional(db, userId, new Date(), 'Video');
  const upload = await db.listingVideoUpload.findUnique({ where: { url } });
  if (!isListingVideoUrl(url) || !upload || upload.ownerId !== userId || upload.bytes > VIDEO_MAX_BYTES || upload.durationSeconds > VIDEO_MAX_SECONDS) {
    throw new AppError(400, 'INVALID_VIDEO', 'Video cần được tải lên từ tài khoản của bạn.');
  }
}

export async function readListingVideo(name: string) {
  if (!NAME.test(name)) throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy video.');
  const file = await readStored(VIDEO_AREA, name);
  if (!file) throw new AppError(404, 'MEDIA_NOT_FOUND', 'Không tìm thấy video.');
  return file;
}
