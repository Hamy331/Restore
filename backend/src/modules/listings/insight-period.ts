const DAY_MS = 86_400_000;
const VN_OFFSET_MS = 7 * 3_600_000;

/** Ngày lịch Việt Nam, không phụ thuộc múi giờ của máy chạy. */
export const vietnamDay = (now: Date, back = 0) =>
  new Date(+now + VN_OFFSET_MS - back * DAY_MS).toISOString().slice(0, 10);

/** Hai kỳ 7 ngày trọn vẹn; ngày kết thúc trả về là ngày cuối, có tính trong kỳ. */
export function insightPeriod(now: Date) {
  return {
    periodStart: vietnamDay(now, 7), periodEnd: vietnamDay(now, 1),
    previousStart: vietnamDay(now, 14), previousEnd: vietnamDay(now, 8),
    untilDay: vietnamDay(now), timezone: 'Asia/Ho_Chi_Minh',
  };
}

export function insightCoverage(since: Date | null, now: Date) {
  const period = insightPeriod(now);
  // Bắt đầu giữa ngày cũng chưa đo đủ ngày đó.
  return {
    since: since?.toISOString() ?? null,
    currentComplete: !!since && +since <= +new Date(`${period.periodStart}T00:00:00+07:00`),
    comparisonAvailable: !!since && +since <= +new Date(`${period.previousStart}T00:00:00+07:00`),
  };
}
