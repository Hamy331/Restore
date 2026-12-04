import assert from 'node:assert/strict';
import { test } from 'node:test';
import { cooldownUntil, DAY, nextFreeStart, peakOverlap, posterPrice, posterState } from '../../../../src/modules/partners/poster.rules.js';

const now = new Date('2026-12-04T03:00:00Z');
const at = (days: number) => new Date(now.getTime() + days * DAY);
const range = (from: number, to: number) => ({ startsAt: at(from), endsAt: at(to) });

test('posterPrice reads the configured price of each package', () => {
  const config = { posterPrice3d: 150, posterPrice7d: 315, posterPrice14d: 560 };
  assert.deepEqual([3, 7, 14].map((days) => posterPrice(config, days as 3 | 7 | 14)), [150, 315, 560]);
});

test('posterState follows status and the running window', () => {
  const window = range(1, 8);
  assert.equal(posterState({ status: 'PENDING', ...window }, now), 'PENDING');
  assert.equal(posterState({ status: 'PENDING', ...range(-9, -2) }, now), 'ENDED');
  assert.equal(posterState({ status: 'APPROVED', ...window }, now), 'SCHEDULED');
  assert.equal(posterState({ status: 'APPROVED', ...range(-1, 6) }, now), 'RUNNING');
  assert.equal(posterState({ status: 'APPROVED', ...range(-8, -1) }, now), 'ENDED');
  assert.equal(posterState({ status: 'REJECTED', ...window }, now), 'REJECTED');
  assert.equal(posterState({ status: 'STOPPED', ...range(-1, 6) }, now), 'STOPPED');
});

test('three rejections within the window lock submissions for 7 days after the latest one', () => {
  assert.equal(cooldownUntil([at(-1), at(-2)], now), null);
  assert.deepEqual(cooldownUntil([at(-1), at(-2), at(-20)], now), at(6));
  assert.equal(cooldownUntil([at(-8), at(-9), at(-10)], now), null);
});

test('peakOverlap counts the busiest moment, not every poster touching the window', () => {
  // Hai poster nối tiếp nhau chỉ chiếm một chỗ; poster chồng lên cả hai thì thành hai
  const taken = [range(0, 3), range(3, 6), range(5, 9)];
  assert.equal(peakOverlap(taken, at(0), at(7)), 2);
  assert.equal(peakOverlap(taken, at(0), at(5)), 1);
  assert.equal(peakOverlap(taken, at(9), at(12)), 0);
  // Khung kết thúc đúng lúc poster khác bắt đầu thì không chồng
  assert.equal(peakOverlap([range(7, 14)], at(0), at(7)), 0);
});

test('nextFreeStart finds the earliest release that fits the whole package', () => {
  const full = [range(-1, 2), range(-1, 4), range(0, 6), range(0, 13), range(1, 10)];
  const latest = at(14);
  assert.deepEqual(nextFreeStart(full, at(0), 3, 5, latest), at(2));
  assert.deepEqual(nextFreeStart(full, at(0), 3, 6, latest), at(0));
  // Gói 7 ngày từ ngày 2 vẫn chồng lên 4 poster còn lại + poster mới = vẫn dưới 5 chỗ
  assert.deepEqual(nextFreeStart(full, at(0), 7, 5, latest), at(2));
  assert.equal(nextFreeStart(full, at(0), 3, 0, latest), null);
  // Chỗ nhả sau ngày muộn nhất được hẹn thì không tính
  const busy = Array.from({ length: 5 }, () => range(0, 20));
  assert.equal(nextFreeStart(busy, at(0), 3, 5, latest), null);
});
